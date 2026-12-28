import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'formatters.dart';
import 'models.dart';

class _UserRecord {
  final String id;
  String fullName;
  String phone;
  final String accountNumber;
  String passwordSalt;
  String passwordHash;
  int balance;
  bool isVip;
  bool welcomeBonusGranted;
  UserStatus status;
  final DateTime createdAt;

  _UserRecord({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.accountNumber,
    required this.passwordSalt,
    required this.passwordHash,
    required this.balance,
    required this.isVip,
    required this.welcomeBonusGranted,
    required this.status,
    required this.createdAt,
  });

  User snapshot() => User(
        id: id,
        fullName: fullName,
        phone: phone,
        accountNumber: accountNumber,
        balance: balance,
        isVip: isVip,
        welcomeBonusGranted: welcomeBonusGranted,
        status: status,
        createdAt: createdAt,
      );
}

class _AdminRecord {
  final String id;
  final String username;
  final String name;
  final String salt;
  final String hash;

  const _AdminRecord({
    required this.id,
    required this.username,
    required this.name,
    required this.salt,
    required this.hash,
  });
}

/// In-app implementation of the SODA BANK server contract.
///
/// It mirrors the production API rules: signed JWT sessions, role checks for
/// every admin action, balances kept only here, atomic single-step transfers,
/// idempotent admin approvals and server-side validation. No balance or
/// permission decision is taken from the UI layer.
class Backend {
  Backend() {
    _seed();
  }

  static const int welcomeBonusAmount = 50000;
  static const int maxAmount = 999999999;
  static const String demoAdminUsername = 'admin';
  static const String demoAdminPassword = 'soda2026';

  final Random _random = Random.secure();
  late final String _jwtSecret = base64Url.encode(
    List<int>.generate(32, (_) => _random.nextInt(256)),
  );

  final Map<String, _UserRecord> _users = {};
  final Map<String, String> _accountByNumber = {};
  final Map<String, String> _phoneIndex = {};
  final Map<String, _AdminRecord> _admins = {};
  final List<WalletTransaction> _transactions = [];
  final List<MoneyRequest> _requests = [];
  final List<AppNotification> _notifications = [];
  final List<AdminActivity> _activity = [];

  int _userSeq = 0;
  int _accountSeq = 0;
  int _txSeq = 0;
  int _requestSeq = 0;
  int _depositSeq = 0;
  int _withdrawSeq = 0;
  int _notifSeq = 0;
  int _activitySeq = 0;

  // ---------------------------------------------------------------------------
  // Core helpers
  // ---------------------------------------------------------------------------

  String _newSalt() => base64Url.encode(
        List<int>.generate(16, (_) => _random.nextInt(256)),
      );

  String _hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  String _cleanPhone(String phone) =>
      phone.replaceAll(RegExp(r'[\s\-()]'), '').trim();

  bool _isValidPhone(String phone) =>
      RegExp(r'^\+?\d{9,15}$').hasMatch(_cleanPhone(phone));

  String _newUserId() => 'USR-${(++_userSeq).toString().padLeft(4, '0')}';

  String _allocateAccount() {
    String account;
    do {
      final seq = _accountSeq++;
      account = seq < 9000
          ? '${1230000 + seq}'
          : '${10000000 + (seq - 9000)}';
    } while (_accountByNumber.containsKey(account));
    return account;
  }

  String _base64Json(Map<String, dynamic> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');

  String _sign(String input) => base64Url
      .encode(Hmac(sha256, utf8.encode(_jwtSecret)).convert(utf8.encode(input)).bytes)
      .replaceAll('=', '');

  String _issueToken({
    required String subject,
    required String role,
    required String name,
    required Duration ttl,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final header = _base64Json({'alg': 'HS256', 'typ': 'JWT'});
    final payload = _base64Json({
      'sub': subject,
      'role': role,
      'name': name,
      'iat': now,
      'exp': now + ttl.inSeconds,
    });
    final signingInput = '$header.$payload';
    return '$signingInput.${_sign(signingInput)}';
  }

  bool _safeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  Map<String, dynamic> _verifyToken(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      throw const ApiException('الجلسة غير صالحة. يرجى تسجيل الدخول مجدداً.', 'UNAUTHORIZED');
    }
    final expected = _sign('${parts[0]}.${parts[1]}');
    if (!_safeEquals(expected, parts[2])) {
      throw const ApiException('الجلسة غير صالحة. يرجى تسجيل الدخول مجدداً.', 'UNAUTHORIZED');
    }
    Map<String, dynamic> payload;
    try {
      final decoded = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      payload = Map<String, dynamic>.from(jsonDecode(decoded) as Map);
    } catch (_) {
      throw const ApiException('الجلسة غير صالحة. يرجى تسجيل الدخول مجدداً.', 'UNAUTHORIZED');
    }
    final exp = payload['exp'];
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (exp is! int || now > exp) {
      throw const ApiException('انتهت صلاحية الجلسة. يرجى تسجيل الدخول مجدداً.', 'TOKEN_EXPIRED');
    }
    return payload;
  }

  _UserRecord _requireUser(String token) {
    final claims = _verifyToken(token);
    if (claims['role'] != 'user') {
      throw const ApiException('هذا الإجراء متاح لحساب مستخدم فقط.', 'FORBIDDEN');
    }
    final user = _users[claims['sub']];
    if (user == null) {
      throw const ApiException('الحساب غير موجود.', 'UNAUTHORIZED');
    }
    return user;
  }

  _AdminRecord _requireAdmin(String token) {
    final claims = _verifyToken(token);
    if (claims['role'] != 'admin') {
      throw const ApiException('صلاحيات الإدارة مطلوبة لهذا الإجراء.', 'FORBIDDEN');
    }
    for (final admin in _admins.values) {
      if (admin.id == claims['sub']) return admin;
    }
    throw const ApiException('حساب الإدارة غير موجود.', 'UNAUTHORIZED');
  }

  void _requireFinancialAccess(_UserRecord user) {
    if (user.status == UserStatus.frozen) {
      throw const ApiException('الحساب مجمد. لا يمكن تنفيذ عمليات مالية حالياً.', 'ACCOUNT_FROZEN');
    }
    if (user.status == UserStatus.restricted) {
      throw const ApiException('الحساب مقيّد. لا يمكن تنفيذ عمليات مالية حتى مراجعة الإدارة.', 'ACCOUNT_RESTRICTED');
    }
  }

  void _validateAmount(int amount) {
    if (amount <= 0) {
      throw const ApiException('أدخل مبلغاً صحيحاً أكبر من صفر.', 'INVALID_AMOUNT');
    }
    if (amount > maxAmount) {
      throw const ApiException('المبلغ يتجاوز الحد الأقصى للعملية الواحدة.', 'AMOUNT_TOO_LARGE');
    }
  }

  WalletTransaction _appendTx({
    required TxType type,
    required int amount,
    required DateTime createdAt,
    String? fromAccount,
    String? fromName,
    String? toAccount,
    String? toName,
    String? note,
    String? requestId,
  }) {
    _txSeq++;
    final tx = WalletTransaction(
      id: 'tx_$_txSeq',
      reference: 'SB-${100000 + _txSeq}',
      type: type,
      amount: amount,
      fromAccount: fromAccount,
      fromName: fromName,
      toAccount: toAccount,
      toName: toName,
      note: note,
      requestId: requestId,
      createdAt: createdAt,
    );
    _transactions.add(tx);
    return tx;
  }

  MoneyRequest _appendRequest({
    required MoneyRequestType type,
    required _UserRecord user,
    required int amount,
    required String method,
    required String externalRef,
    required String proof,
    required RequestStatus status,
    required DateTime createdAt,
    DateTime? decidedAt,
    String? decisionReason,
    bool verifiedFunds = false,
  }) {
    _requestSeq++;
    final reference = type == MoneyRequestType.deposit
        ? 'DEP-${1000 + (++_depositSeq)}'
        : 'WDR-${2000 + (++_withdrawSeq)}';
    final request = MoneyRequest(
      id: 'req_$_requestSeq',
      reference: reference,
      type: type,
      userId: user.id,
      userName: user.fullName,
      userAccount: user.accountNumber,
      amount: amount,
      method: method,
      externalRef: externalRef,
      proof: proof,
      status: status,
      createdAt: createdAt,
      decidedAt: decidedAt,
      decisionReason: decisionReason,
      verifiedFunds: verifiedFunds,
    );
    _requests.add(request);
    return request;
  }

  AppNotification _addNotification(
    _UserRecord user,
    String title,
    String body, {
    required NotificationTone tone,
    DateTime? at,
    bool read = false,
  }) {
    _notifSeq++;
    final notification = AppNotification(
      id: 'ntf_$_notifSeq',
      userId: user.id,
      title: title,
      body: body,
      createdAt: at ?? DateTime.now(),
      read: read,
      tone: tone,
    );
    _notifications.add(notification);
    return notification;
  }

  void _logAdmin(_AdminRecord admin, String action, String target, String details) {
    _activitySeq++;
    _activity.add(AdminActivity(
      id: 'act_$_activitySeq',
      actor: admin.name,
      action: action,
      target: target,
      details: details,
      createdAt: DateTime.now(),
    ));
  }

  // ---------------------------------------------------------------------------
  // Seeding
  // ---------------------------------------------------------------------------

  void _seed() {
    final now = DateTime.now();
    final adminSalt = _newSalt();
    _admins['admin'] = _AdminRecord(
      id: 'ADM-0001',
      username: demoAdminUsername,
      name: 'إدارة SODA BANK',
      salt: adminSalt,
      hash: _hashPassword(demoAdminPassword, adminSalt),
    );

    final names = <String>[
      'محمد أحمد عثمان',
      'فاطمة عبد الله',
      'علي حسن إبراهيم',
      'نور الهدى يوسف',
      'خالد الطيب',
      'سارة عبد الرحمن',
    ];
    final phones = <String>[
      '0912345678',
      '0923456789',
      '0934567890',
      '0945678901',
      '0956789012',
      '0967890123',
    ];
    final ages = <int>[95, 120, 80, 65, 40, 28];
    final users = <_UserRecord>[];
    for (var i = 0; i < names.length; i++) {
      final createdAt = now.subtract(Duration(days: ages[i]));
      final salt = _newSalt();
      final user = _UserRecord(
        id: _newUserId(),
        fullName: names[i],
        phone: phones[i],
        accountNumber: _allocateAccount(),
        passwordSalt: salt,
        passwordHash: _hashPassword('123456', salt),
        balance: 0,
        isVip: i < 5,
        welcomeBonusGranted: false,
        status: UserStatus.active,
        createdAt: createdAt,
      );
      _users[user.id] = user;
      _accountByNumber[user.accountNumber] = user.id;
      _phoneIndex[_cleanPhone(user.phone)] = user.id;
      _grantWelcomeBonus(user, createdAt.add(const Duration(minutes: 2)), notify: false, read: true);
      users.add(user);
    }

    // Approved deposits and withdrawals (history + balances).
    _seedApprovedDeposit(
      users[1],
      75000,
      'بنكك',
      'BK-552190',
      'رقم العملية 778120 - تحويل من بنك الخرطوم',
      now.subtract(const Duration(days: 20)),
    );
    _seedApprovedDeposit(
      users[2],
      200000,
      'فوري',
      'F-339201',
      'رقم الإيصال 339201 - وكالة فوري',
      now.subtract(const Duration(days: 15)),
    );
    _seedApprovedDeposit(
      users[0],
      120000,
      'بنكك',
      'BK-661024',
      'تحويل من بنك الخرطوم - عملية 445120',
      now.subtract(const Duration(days: 12)),
    );
    _seedApprovedDeposit(
      users[4],
      30000,
      'تحويل بنكي',
      'TB-88120',
      'حوالة بنكية 88120 - بنك الخرطوم',
      now.subtract(const Duration(days: 10)),
    );
    _seedApprovedWithdrawal(
      users[4],
      20000,
      'بنكك',
      'محفظة بنكك 0956789012',
      now.subtract(const Duration(days: 4)),
    );

    // Transfers.
    _seedTransfer(users[1], users[0], 40000, 'مشاركة مصاريف الرحلة', now.subtract(const Duration(days: 6)));
    _seedTransfer(users[0], users[5], 25000, 'سداد قيمة الطلب', now.subtract(const Duration(days: 3)));

    // Rejected deposit.
    final rejectedAt = now.subtract(const Duration(days: 3, hours: 2));
    final rejectedDeposit = _appendRequest(
      type: MoneyRequestType.deposit,
      user: users[0],
      amount: 18000,
      method: 'تحويل بنكي',
      externalRef: 'TR-2291',
      proof: 'رقم الحوالة 2291 - بنك الخرطوم',
      status: RequestStatus.rejected,
      createdAt: rejectedAt.subtract(const Duration(hours: 3)),
      decidedAt: rejectedAt,
      decisionReason: 'لم يتم العثور على إيداع مطابق في كشف الحساب البنكي. يرجى مراجعة رقم المرجع.',
    );

    // Pending deposits.
    final pendingDeposit0 = _appendRequest(
      type: MoneyRequestType.deposit,
      user: users[0],
      amount: 35000,
      method: 'بنكك',
      externalRef: 'BK-884210',
      proof: 'رقم العملية 993311 - تحويل من بنك الخرطوم',
      status: RequestStatus.pending,
      createdAt: now.subtract(const Duration(days: 1)),
    );
    final pendingDeposit3 = _appendRequest(
      type: MoneyRequestType.deposit,
      user: users[3],
      amount: 65000,
      method: 'فوري',
      externalRef: 'F-771204',
      proof: 'إيصال فوري 771204 - وكالة العمارات',
      status: RequestStatus.pending,
      createdAt: now.subtract(const Duration(hours: 8)),
    );

    // Pending withdrawals.
    final pendingWithdraw0 = _appendRequest(
      type: MoneyRequestType.withdrawal,
      user: users[0],
      amount: 15000,
      method: 'بنكك',
      externalRef: 'غير متوفر',
      proof: 'محفظة بنكك 0912345678',
      status: RequestStatus.pending,
      createdAt: now.subtract(const Duration(hours: 5)),
    );
    final pendingWithdraw5 = _appendRequest(
      type: MoneyRequestType.withdrawal,
      user: users[5],
      amount: 10000,
      method: 'تحويل بنكي',
      externalRef: 'غير متوفر',
      proof: 'حساب بنك الخرطوم 2200119988',
      status: RequestStatus.pending,
      createdAt: now.subtract(const Duration(hours: 2)),
    );

    // Notifications for the demo account.
    _addNotification(
      users[0],
      'تحويل وارد',
      'استلمت 40,000 SDG من فاطمة عبد الله.',
      tone: NotificationTone.success,
      at: now.subtract(const Duration(days: 6)),
      read: true,
    );
    _addNotification(
      users[0],
      'تحويل صادر',
      'تم تحويل 25,000 SDG إلى سارة عبد الرحمن.',
      tone: NotificationTone.info,
      at: now.subtract(const Duration(days: 3)),
      read: true,
    );
    _addNotification(
      users[0],
      'تم رفض طلب الإيداع',
      'طلب الإيداع ${rejectedDeposit.reference} بقيمة ${formatSdg(rejectedDeposit.amount)} SDG مرفوض. السبب: لم يتم العثور على إيداع مطابق في كشف الحساب البنكي.',
      tone: NotificationTone.error,
      at: rejectedAt,
    );
    _addNotification(
      users[0],
      'طلب إيداع قيد المراجعة',
      'طلبك ${pendingDeposit0.reference} بقيمة 35,000 SDG قيد المراجعة. لا يُضاف المبلغ قبل تحقق الإدارة من وصول الأموال.',
      tone: NotificationTone.info,
      at: pendingDeposit0.createdAt,
    );
    _addNotification(
      users[0],
      'طلب سحب قيد المراجعة',
      'طلب السحب ${pendingWithdraw0.reference} بقيمة 15,000 SDG بانتظار موافقة الإدارة.',
      tone: NotificationTone.info,
      at: pendingWithdraw0.createdAt,
    );
    _addNotification(
      users[3],
      'طلب إيداع قيد المراجعة',
      'طلبك ${pendingDeposit3.reference} بقيمة 65,000 SDG قيد المراجعة.',
      tone: NotificationTone.info,
      at: pendingDeposit3.createdAt,
    );
    _addNotification(
      users[5],
      'طلب سحب قيد المراجعة',
      'طلب السحب ${pendingWithdraw5.reference} بقيمة 10,000 SDG بانتظار موافقة الإدارة.',
      tone: NotificationTone.info,
      at: pendingWithdraw5.createdAt,
    );

    // Seed admin activity (newest first after sorting in the query).
    _seedActivity('اعتماد طلب إيداع', '1230000', 'طلب بقيمة 120,000 SDG • تم التحقق من وصول الأموال', now.subtract(const Duration(days: 12)));
    _seedActivity('اعتماد طلب إيداع', '1230002', 'طلب بقيمة 200,000 SDG • تم التحقق من وصول الأموال', now.subtract(const Duration(days: 15)));
    _seedActivity('اعتماد طلب إيداع', '1230001', 'طلب بقيمة 75,000 SDG • تم التحقق من وصول الأموال', now.subtract(const Duration(days: 20)));
    _seedActivity('اعتماد طلب سحب', '1230004', 'طلب بقيمة 20,000 SDG • تم التحقق من بيانات المستفيد', now.subtract(const Duration(days: 4)));
    _seedActivity('رفض طلب إيداع', '1230000', 'طلب بقيمة 18,000 SDG • السبب: لا يوجد إيداع مطابق', rejectedAt);
    _seedActivity('تهيئة النظام', 'النظام', 'تهيئة قاعدة البيانات وتفعيل عضوية VIP للحسابات 1230000–1230004', now.subtract(const Duration(days: 120)));
  }

  void _grantWelcomeBonus(_UserRecord user, DateTime at, {required bool notify, bool read = false}) {
    if (user.welcomeBonusGranted) return;
    user.welcomeBonusGranted = true;
    user.balance += welcomeBonusAmount;
    _appendTx(
      type: TxType.welcomeBonus,
      amount: welcomeBonusAmount,
      toAccount: user.accountNumber,
      toName: user.fullName,
      note: 'WELCOME BONUS',
      createdAt: at,
    );
    if (notify) {
      _addNotification(
        user,
        'مرحباً بك في SODA BANK',
        'أُضيفت مكافأة ترحيبية بقيمة 50,000 SDG إلى محفظتك مرة واحدة.',
        tone: NotificationTone.success,
        at: at,
      );
    }
  }

  void _seedApprovedDeposit(
    _UserRecord user,
    int amount,
    String method,
    String externalRef,
    String proof,
    DateTime decidedAt,
  ) {
    final request = _appendRequest(
      type: MoneyRequestType.deposit,
      user: user,
      amount: amount,
      method: method,
      externalRef: externalRef,
      proof: proof,
      status: RequestStatus.approved,
      createdAt: decidedAt.subtract(const Duration(hours: 2)),
      decidedAt: decidedAt,
      decisionReason: 'تم التحقق من وصول الأموال وإضافة الرصيد.',
      verifiedFunds: true,
    );
    user.balance += amount;
    _appendTx(
      type: TxType.deposit,
      amount: amount,
      toAccount: user.accountNumber,
      toName: user.fullName,
      note: method,
      requestId: request.id,
      createdAt: decidedAt,
    );
    _addNotification(
      user,
      'تمت الموافقة على طلب الإيداع',
      'تمت إضافة ${formatSdg(amount)} SDG إلى رصيدك بعد التحقق من وصول الأموال.',
      tone: NotificationTone.success,
      at: decidedAt,
      read: true,
    );
  }

  void _seedApprovedWithdrawal(
    _UserRecord user,
    int amount,
    String method,
    String destination,
    DateTime decidedAt,
  ) {
    final request = _appendRequest(
      type: MoneyRequestType.withdrawal,
      user: user,
      amount: amount,
      method: method,
      externalRef: 'غير متوفر',
      proof: destination,
      status: RequestStatus.approved,
      createdAt: decidedAt.subtract(const Duration(hours: 4)),
      decidedAt: decidedAt,
      decisionReason: 'تم التحقق من بيانات المستفيد وخصم المبلغ.',
      verifiedFunds: true,
    );
    user.balance -= amount;
    _appendTx(
      type: TxType.withdrawal,
      amount: amount,
      fromAccount: user.accountNumber,
      fromName: user.fullName,
      note: '$method • $destination',
      requestId: request.id,
      createdAt: decidedAt,
    );
    _addNotification(
      user,
      'تمت الموافقة على طلب السحب',
      'تم خصم ${formatSdg(amount)} SDG من رصيدك وتحويلها إلى $destination.',
      tone: NotificationTone.success,
      at: decidedAt,
      read: true,
    );
  }

  void _seedTransfer(_UserRecord from, _UserRecord to, int amount, String note, DateTime at) {
    from.balance -= amount;
    to.balance += amount;
    _appendTx(
      type: TxType.transfer,
      amount: amount,
      fromAccount: from.accountNumber,
      fromName: from.fullName,
      toAccount: to.accountNumber,
      toName: to.fullName,
      note: note,
      createdAt: at,
    );
    _addNotification(
      from,
      'تحويل صادر',
      'تم تحويل ${formatSdg(amount)} SDG إلى ${to.fullName}.',
      tone: NotificationTone.info,
      at: at,
      read: true,
    );
    _addNotification(
      to,
      'تحويل وارد',
      'استلمت ${formatSdg(amount)} SDG من ${from.fullName}.',
      tone: NotificationTone.success,
      at: at,
      read: true,
    );
  }

  void _seedActivity(String action, String target, String details, DateTime at) {
    _activitySeq++;
    _activity.add(AdminActivity(
      id: 'act_$_activitySeq',
      actor: 'إدارة SODA BANK',
      action: action,
      target: target,
      details: details,
      createdAt: at,
    ));
  }

  // ---------------------------------------------------------------------------
  // Public user API
  // ---------------------------------------------------------------------------

  String register({
    required String fullName,
    required String phone,
    required String password,
  }) {
    final name = fullName.trim();
    final cleanPhone = _cleanPhone(phone);
    if (name.length < 3) {
      throw const ApiException('يرجى إدخال الاسم الثلاثي كما في الهوية.', 'INVALID_NAME');
    }
    if (!_isValidPhone(cleanPhone)) {
      throw const ApiException('أدخل رقم هاتف صحيحاً (9 إلى 15 رقماً).', 'INVALID_PHONE');
    }
    if (_phoneIndex.containsKey(cleanPhone)) {
      throw const ApiException('رقم الهاتف مسجّل مسبقاً. يمكنك تسجيل الدخول.', 'PHONE_EXISTS');
    }
    if (password.length < 6) {
      throw const ApiException('كلمة المرور يجب ألا تقل عن 6 أحرف.', 'WEAK_PASSWORD');
    }
    final salt = _newSalt();
    final user = _UserRecord(
      id: _newUserId(),
      fullName: name,
      phone: cleanPhone,
      accountNumber: _allocateAccount(),
      passwordSalt: salt,
      passwordHash: _hashPassword(password, salt),
      balance: 0,
      isVip: false,
      welcomeBonusGranted: false,
      status: UserStatus.active,
      createdAt: DateTime.now(),
    );
    _users[user.id] = user;
    _accountByNumber[user.accountNumber] = user.id;
    _phoneIndex[cleanPhone] = user.id;
    final now = DateTime.now();
    _appendTx(
      type: TxType.welcomeBonus,
      amount: welcomeBonusAmount,
      toAccount: user.accountNumber,
      toName: user.fullName,
      note: 'WELCOME BONUS',
      createdAt: now,
    );
    user.welcomeBonusGranted = true;
    user.balance = welcomeBonusAmount;
    _addNotification(
      user,
      'مرحباً بك في SODA BANK',
      'أُضيفت مكافأة ترحيبية بقيمة 50,000 SDG إلى محفظتك مرة واحدة.',
      tone: NotificationTone.success,
      at: now,
    );
    return _issueToken(
      subject: user.id,
      role: 'user',
      name: user.fullName,
      ttl: const Duration(days: 7),
    );
  }

  String login({required String identifier, required String password}) {
    final id = identifier.trim();
    _UserRecord? user;
    if (_accountByNumber.containsKey(id)) {
      user = _users[_accountByNumber[id]];
    } else {
      final phoneKey = _cleanPhone(id);
      if (_phoneIndex.containsKey(phoneKey)) {
        user = _users[_phoneIndex[phoneKey]];
      }
    }
    if (user == null) {
      throw const ApiException('رقم الحساب أو الهاتف غير مسجّل لدينا.', 'NOT_FOUND');
    }
    if (!_safeEquals(_hashPassword(password, user.passwordSalt), user.passwordHash)) {
      throw const ApiException('كلمة المرور غير صحيحة. حاول مرة أخرى.', 'INVALID_CREDENTIALS');
    }
    if (user.status == UserStatus.frozen) {
      throw const ApiException('هذا الحساب مجمد حالياً. يرجى التواصل مع خدمة العملاء.', 'ACCOUNT_FROZEN');
    }
    return _issueToken(
      subject: user.id,
      role: 'user',
      name: user.fullName,
      ttl: const Duration(days: 7),
    );
  }

  String adminLogin({required String username, required String password}) {
    final admin = _admins[username.trim().toLowerCase()];
    if (admin == null ||
        !_safeEquals(_hashPassword(password, admin.salt), admin.hash)) {
      throw const ApiException('بيانات دخول الإدارة غير صحيحة.', 'INVALID_CREDENTIALS');
    }
    return _issueToken(
      subject: admin.id,
      role: 'admin',
      name: admin.name,
      ttl: const Duration(hours: 12),
    );
  }

  AdminSession adminSession(String token) {
    final admin = _requireAdmin(token);
    return AdminSession(name: admin.name, username: admin.username);
  }

  User me(String token) => _requireUser(token).snapshot();

  User updateProfile(String token, {required String fullName, required String phone}) {
    final user = _requireUser(token);
    final name = fullName.trim();
    final cleanPhone = _cleanPhone(phone);
    if (name.length < 3) {
      throw const ApiException('يرجى إدخال الاسم الثلاثي كما في الهوية.', 'INVALID_NAME');
    }
    if (!_isValidPhone(cleanPhone)) {
      throw const ApiException('أدخل رقم هاتف صحيحاً (9 إلى 15 رقماً).', 'INVALID_PHONE');
    }
    final owner = _phoneIndex[cleanPhone];
    if (owner != null && owner != user.id) {
      throw const ApiException('رقم الهاتف مستخدم من قبل حساب آخر.', 'PHONE_EXISTS');
    }
    _phoneIndex.remove(_cleanPhone(user.phone));
    user.fullName = name;
    user.phone = cleanPhone;
    _phoneIndex[cleanPhone] = user.id;
    return user.snapshot();
  }

  void changePassword(String token, {required String currentPassword, required String newPassword}) {
    final user = _requireUser(token);
    if (!_safeEquals(_hashPassword(currentPassword, user.passwordSalt), user.passwordHash)) {
      throw const ApiException('كلمة المرور الحالية غير صحيحة.', 'INVALID_CREDENTIALS');
    }
    if (newPassword.length < 6) {
      throw const ApiException('كلمة المرور الجديدة يجب ألا تقل عن 6 أحرف.', 'WEAK_PASSWORD');
    }
    if (newPassword == currentPassword) {
      throw const ApiException('كلمة المرور الجديدة يجب أن تختلف عن الحالية.', 'SAME_PASSWORD');
    }
    final salt = _newSalt();
    user.passwordSalt = salt;
    user.passwordHash = _hashPassword(newPassword, salt);
  }

  Recipient lookupRecipient(String token, String accountNumber) {
    final user = _requireUser(token);
    final account = normalizeDigits(accountNumber).trim();
    if (!RegExp(r'^\d{7,8}$').hasMatch(account)) {
      throw const ApiException('رقم الحساب يجب أن يتكون من 7 أو 8 أرقام.', 'INVALID_ACCOUNT');
    }
    if (account == user.accountNumber) {
      throw const ApiException('لا يمكنك التحويل إلى حسابك الشخصي.', 'SELF_TRANSFER');
    }
    final recipient = _users[_accountByNumber[account]];
    if (recipient == null) {
      throw const ApiException('رقم الحساب غير موجود. تحقق من الرقم وحاول مجدداً.', 'RECIPIENT_NOT_FOUND');
    }
    if (recipient.status == UserStatus.frozen) {
      throw const ApiException('حساب المستلم مجمد حالياً ولا يمكنه استقبال التحويلات.', 'RECIPIENT_FROZEN');
    }
    if (recipient.status == UserStatus.restricted) {
      throw const ApiException('حساب المستلم مقيّد حالياً ولا يمكنه استقبال التحويلات.', 'RECIPIENT_RESTRICTED');
    }
    return Recipient(
      accountNumber: recipient.accountNumber,
      fullName: recipient.fullName,
      isVip: recipient.isVip,
      status: recipient.status,
    );
  }

  WalletTransaction transfer(
    String token, {
    required String toAccount,
    required int amount,
    String? note,
  }) {
    final sender = _requireUser(token);
    _validateAmount(amount);
    _requireFinancialAccess(sender);
    final account = normalizeDigits(toAccount).trim();
    if (account == sender.accountNumber) {
      throw const ApiException('لا يمكنك التحويل إلى حسابك الشخصي.', 'SELF_TRANSFER');
    }
    final recipient = _users[_accountByNumber[account]];
    if (recipient == null) {
      throw const ApiException('رقم حساب المستلم غير موجود.', 'RECIPIENT_NOT_FOUND');
    }
    if (recipient.status != UserStatus.active) {
      throw ApiException(
        recipient.status == UserStatus.frozen
            ? 'حساب المستلم مجمد حالياً ولا يمكنه استقبال التحويلات.'
            : 'حساب المستلم مقيّد حالياً ولا يمكنه استقبال التحويلات.',
        'RECIPIENT_UNAVAILABLE',
      );
    }
    if (sender.balance < amount) {
      throw const ApiException('الرصيد غير كافٍ لإتمام التحويل.', 'INSUFFICIENT_FUNDS');
    }

    // Atomic block: both balance updates and the ledger entry happen together.
    sender.balance -= amount;
    recipient.balance += amount;
    final now = DateTime.now();
    final cleanNote = (note ?? '').trim();
    final tx = _appendTx(
      type: TxType.transfer,
      amount: amount,
      fromAccount: sender.accountNumber,
      fromName: sender.fullName,
      toAccount: recipient.accountNumber,
      toName: recipient.fullName,
      note: cleanNote.isEmpty ? null : cleanNote,
      createdAt: now,
    );
    _addNotification(
      sender,
      'تحويل صادر',
      'تم تحويل ${formatSdg(amount)} SDG إلى ${recipient.fullName} (${recipient.accountNumber}).',
      tone: NotificationTone.info,
      at: now,
    );
    _addNotification(
      recipient,
      'تحويل وارد',
      'استلمت ${formatSdg(amount)} SDG من ${sender.fullName} (${sender.accountNumber}).',
      tone: NotificationTone.success,
      at: now,
    );
    return tx;
  }

  List<WalletTransaction> transactionsFor(String token) {
    final user = _requireUser(token);
    return _transactions
        .where((tx) => tx.involves(user.accountNumber))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<MoneyRequest> requestsFor(String token, MoneyRequestType type) {
    final user = _requireUser(token);
    return _requests
        .where((request) => request.userId == user.id && request.type == type)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  MoneyRequest requestDeposit(
    String token, {
    required int amount,
    required String method,
    required String externalRef,
    required String proof,
  }) {
    final user = _requireUser(token);
    _validateAmount(amount);
    _requireFinancialAccess(user);
    final cleanMethod = method.trim();
    final cleanRef = externalRef.trim();
    final cleanProof = proof.trim();
    if (cleanMethod.isEmpty) {
      throw const ApiException('اختر طريقة الإيداع.', 'INVALID_METHOD');
    }
    if (cleanRef.length < 4) {
      throw const ApiException('أدخل رقم مرجع صحيحاً (4 أحرف على الأقل).', 'INVALID_REFERENCE');
    }
    if (cleanProof.length < 4) {
      throw const ApiException('أدخل إثبات التحويل (رقم العملية أو رقم الإيصال).', 'INVALID_PROOF');
    }
    final duplicate = _requests.any(
      (r) =>
          r.type == MoneyRequestType.deposit &&
          r.status != RequestStatus.rejected &&
          r.externalRef.trim().toLowerCase() == cleanRef.toLowerCase(),
    );
    if (duplicate) {
      throw const ApiException('رقم المرجع مستخدم مسبقاً في طلب إيداع آخر.', 'DUPLICATE_REFERENCE');
    }
    final now = DateTime.now();
    final request = _appendRequest(
      type: MoneyRequestType.deposit,
      user: user,
      amount: amount,
      method: cleanMethod,
      externalRef: cleanRef,
      proof: cleanProof,
      status: RequestStatus.pending,
      createdAt: now,
    );
    _addNotification(
      user,
      'طلب إيداع قيد المراجعة',
      'طلبك ${request.reference} بقيمة ${formatSdg(amount)} SDG قيد المراجعة. لا يُضاف المبلغ قبل تحقق الإدارة من وصول الأموال.',
      tone: NotificationTone.info,
      at: now,
    );
    return request;
  }

  MoneyRequest requestWithdrawal(
    String token, {
    required int amount,
    required String method,
    required String destination,
  }) {
    final user = _requireUser(token);
    _validateAmount(amount);
    _requireFinancialAccess(user);
    final cleanMethod = method.trim();
    final cleanDestination = destination.trim();
    if (cleanMethod.isEmpty) {
      throw const ApiException('اختر طريقة السحب.', 'INVALID_METHOD');
    }
    if (cleanDestination.length < 4) {
      throw const ApiException('أدخل حساب أو محفظة المستفيد.', 'INVALID_DESTINATION');
    }
    if (amount > user.balance) {
      throw const ApiException('المبلغ المطلوب أكبر من رصيدك المتاح.', 'INSUFFICIENT_FUNDS');
    }
    final now = DateTime.now();
    final request = _appendRequest(
      type: MoneyRequestType.withdrawal,
      user: user,
      amount: amount,
      method: cleanMethod,
      externalRef: 'غير متوفر',
      proof: cleanDestination,
      status: RequestStatus.pending,
      createdAt: now,
    );
    _addNotification(
      user,
      'طلب سحب قيد المراجعة',
      'طلب السحب ${request.reference} بقيمة ${formatSdg(amount)} SDG بانتظار موافقة الإدارة. لن يُخصم المبلغ قبل الموافقة.',
      tone: NotificationTone.info,
      at: now,
    );
    return request;
  }

  List<AppNotification> notificationsFor(String token) {
    final user = _requireUser(token);
    return _notifications.where((n) => n.userId == user.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  int unreadNotificationCount(String token) =>
      notificationsFor(token).where((n) => !n.read).length;

  void markNotificationsRead(String token) {
    final user = _requireUser(token);
    for (var i = 0; i < _notifications.length; i++) {
      final n = _notifications[i];
      if (n.userId == user.id && !n.read) {
        _notifications[i] = AppNotification(
          id: n.id,
          userId: n.userId,
          title: n.title,
          body: n.body,
          createdAt: n.createdAt,
          read: true,
          tone: n.tone,
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Admin API (every method verifies an admin JWT)
  // ---------------------------------------------------------------------------

  List<User> adminUsers(String token) {
    _requireAdmin(token);
    final list = _users.values.map((u) => u.snapshot()).toList()
      ..sort((a, b) => a.accountNumber.compareTo(b.accountNumber));
    return list;
  }

  List<WalletTransaction> adminTransactions(String token) {
    _requireAdmin(token);
    return List<WalletTransaction>.from(_transactions)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<MoneyRequest> adminRequests(String token) {
    _requireAdmin(token);
    return List<MoneyRequest>.from(_requests)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<AdminActivity> adminActivity(String token) {
    _requireAdmin(token);
    return List<AdminActivity>.from(_activity)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  AdminStats adminStats(String token) {
    _requireAdmin(token);
    final now = DateTime.now();
    final users = _users.values.toList();
    final pendingDeposits = _requests
        .where((r) => r.type == MoneyRequestType.deposit && r.status == RequestStatus.pending)
        .toList();
    final pendingWithdrawals = _requests
        .where((r) => r.type == MoneyRequestType.withdrawal && r.status == RequestStatus.pending)
        .toList();
    final approvedDeposits = _requests
        .where((r) => r.type == MoneyRequestType.deposit && r.status == RequestStatus.approved)
        .toList();
    final transfers = _transactions.where((t) => t.type == TxType.transfer).toList();
    return AdminStats(
      totalUsers: users.length,
      activeUsers: users.where((u) => u.status == UserStatus.active).length,
      frozenUsers: users.where((u) => u.status == UserStatus.frozen).length,
      restrictedUsers: users.where((u) => u.status == UserStatus.restricted).length,
      vipUsers: users.where((u) => u.isVip).length,
      totalBalance: users.fold(0, (sum, u) => sum + u.balance),
      pendingDeposits: pendingDeposits.length,
      pendingDepositAmount: pendingDeposits.fold(0, (sum, r) => sum + r.amount),
      pendingWithdrawals: pendingWithdrawals.length,
      pendingWithdrawalAmount: pendingWithdrawals.fold(0, (sum, r) => sum + r.amount),
      transferCount: transfers.length,
      transferVolume: transfers.fold(0, (sum, t) => sum + t.amount),
      approvedDeposits: approvedDeposits.length,
      approvedDepositVolume: approvedDeposits.fold(0, (sum, r) => sum + r.amount),
      todayTransactions: _transactions
          .where((t) =>
              t.createdAt.year == now.year &&
              t.createdAt.month == now.month &&
              t.createdAt.day == now.day)
          .length,
    );
  }

  MoneyRequest adminDecideDeposit(
    String token, {
    required String requestId,
    required bool approve,
    required bool verifiedFunds,
    String? note,
  }) {
    final admin = _requireAdmin(token);
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index < 0) {
      throw const ApiException('الطلب غير موجود.', 'NOT_FOUND');
    }
    final request = _requests[index];
    if (request.type != MoneyRequestType.deposit) {
      throw const ApiException('هذا الطلب ليس طلب إيداع.', 'INVALID_REQUEST');
    }
    if (request.status != RequestStatus.pending) {
      throw const ApiException('تمت معالجة هذا الطلب مسبقاً. لا يمكن تكرار الإجراء.', 'ALREADY_PROCESSED');
    }
    final user = _users[request.userId];
    if (user == null) {
      throw const ApiException('صاحب الطلب غير موجود.', 'NOT_FOUND');
    }
    final cleanNote = (note ?? '').trim();
    final now = DateTime.now();

    if (!approve) {
      if (cleanNote.isEmpty) {
        throw const ApiException('يرجى إدخال سبب الرفض.', 'REASON_REQUIRED');
      }
      final updated = request.copyWith(
        status: RequestStatus.rejected,
        decidedAt: now,
        decisionReason: cleanNote,
        verifiedFunds: false,
      );
      _requests[index] = updated;
      _addNotification(
        user,
        'تم رفض طلب الإيداع',
        'طلب الإيداع ${request.reference} بقيمة ${formatSdg(request.amount)} SDG مرفوض. السبب: $cleanNote',
        tone: NotificationTone.error,
        at: now,
      );
      _logAdmin(
        admin,
        'رفض طلب إيداع',
        user.accountNumber,
        '${request.reference} بقيمة ${formatSdg(request.amount)} SDG • السبب: $cleanNote',
      );
      return updated;
    }

    if (!verifiedFunds) {
      throw const ApiException('يجب تأكيد التحقق الفعلي من وصول الأموال قبل الاعتماد.', 'VERIFICATION_REQUIRED');
    }

    // Atomic approval: credit the wallet once and record the ledger entry.
    user.balance += request.amount;
    _appendTx(
      type: TxType.deposit,
      amount: request.amount,
      toAccount: user.accountNumber,
      toName: user.fullName,
      note: '${request.method} • ${request.externalRef}',
      requestId: request.id,
      createdAt: now,
    );
    final updated = request.copyWith(
      status: RequestStatus.approved,
      decidedAt: now,
      decisionReason: cleanNote.isEmpty
          ? 'تم التحقق من وصول الأموال وإضافة الرصيد.'
          : cleanNote,
      verifiedFunds: true,
    );
    _requests[index] = updated;
    _addNotification(
      user,
      'تمت الموافقة على طلب الإيداع',
      'تمت إضافة ${formatSdg(request.amount)} SDG إلى رصيدك بعد التحقق من وصول الأموال (${request.reference}).',
      tone: NotificationTone.success,
      at: now,
    );
    _logAdmin(
      admin,
      'اعتماد طلب إيداع',
      user.accountNumber,
      '${request.reference} بقيمة ${formatSdg(request.amount)} SDG • ${user.fullName} • مرجع ${request.externalRef}',
    );
    return updated;
  }

  MoneyRequest adminDecideWithdrawal(
    String token, {
    required String requestId,
    required bool approve,
    required bool verifiedFunds,
    String? note,
  }) {
    final admin = _requireAdmin(token);
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index < 0) {
      throw const ApiException('الطلب غير موجود.', 'NOT_FOUND');
    }
    final request = _requests[index];
    if (request.type != MoneyRequestType.withdrawal) {
      throw const ApiException('هذا الطلب ليس طلب سحب.', 'INVALID_REQUEST');
    }
    if (request.status != RequestStatus.pending) {
      throw const ApiException('تمت معالجة هذا الطلب مسبقاً. لا يمكن تكرار الإجراء.', 'ALREADY_PROCESSED');
    }
    final user = _users[request.userId];
    if (user == null) {
      throw const ApiException('صاحب الطلب غير موجود.', 'NOT_FOUND');
    }
    final cleanNote = (note ?? '').trim();
    final now = DateTime.now();

    if (!approve) {
      if (cleanNote.isEmpty) {
        throw const ApiException('يرجى إدخال سبب الرفض.', 'REASON_REQUIRED');
      }
      final updated = request.copyWith(
        status: RequestStatus.rejected,
        decidedAt: now,
        decisionReason: cleanNote,
        verifiedFunds: false,
      );
      _requests[index] = updated;
      _addNotification(
        user,
        'تم رفض طلب السحب',
        'طلب السحب ${request.reference} بقيمة ${formatSdg(request.amount)} SDG مرفوض. السبب: $cleanNote',
        tone: NotificationTone.error,
        at: now,
      );
      _logAdmin(
        admin,
        'رفض طلب سحب',
        user.accountNumber,
        '${request.reference} بقيمة ${formatSdg(request.amount)} SDG • السبب: $cleanNote',
      );
      return updated;
    }

    if (!verifiedFunds) {
      throw const ApiException('يجب تأكيد التحقق من بيانات المستفيد وتوفر الرصيد.', 'VERIFICATION_REQUIRED');
    }
    if (user.status == UserStatus.frozen) {
      throw const ApiException('لا يمكن تنفيذ سحب لحساب مجمد.', 'ACCOUNT_FROZEN');
    }
    if (user.balance < request.amount) {
      throw const ApiException('رصيد المستخدم غير كافٍ لتنفيذ السحب.', 'INSUFFICIENT_FUNDS');
    }

    // Atomic approval: debit the wallet once and record the ledger entry.
    user.balance -= request.amount;
    _appendTx(
      type: TxType.withdrawal,
      amount: request.amount,
      fromAccount: user.accountNumber,
      fromName: user.fullName,
      note: '${request.method} • ${request.proof}',
      requestId: request.id,
      createdAt: now,
    );
    final updated = request.copyWith(
      status: RequestStatus.approved,
      decidedAt: now,
      decisionReason: cleanNote.isEmpty
          ? 'تم التحقق من بيانات المستفيد وخصم المبلغ.'
          : cleanNote,
      verifiedFunds: true,
    );
    _requests[index] = updated;
    _addNotification(
      user,
      'تمت الموافقة على طلب السحب',
      'تم خصم ${formatSdg(request.amount)} SDG من رصيدك وتحويلها إلى ${request.proof} (${request.reference}).',
      tone: NotificationTone.success,
      at: now,
    );
    _logAdmin(
      admin,
      'اعتماد طلب سحب',
      user.accountNumber,
      '${request.reference} بقيمة ${formatSdg(request.amount)} SDG • ${user.fullName} • المستفيد: ${request.proof}',
    );
    return updated;
  }

  User adminAdjustBalance(
    String token, {
    required String accountNumber,
    required String mode,
    int? amount,
    required String reason,
  }) {
    final admin = _requireAdmin(token);
    final user = _users[_accountByNumber[accountNumber]];
    if (user == null) {
      throw const ApiException('المستخدم غير موجود.', 'NOT_FOUND');
    }
    final cleanReason = reason.trim();
    if (cleanReason.length < 2) {
      throw const ApiException('يرجى إدخال سبب الإجراء.', 'REASON_REQUIRED');
    }
    final now = DateTime.now();
    final before = user.balance;

    if (mode == 'reset') {
      if (before == 0) {
        throw const ApiException('رصيد الحساب صفر بالفعل.', 'ZERO_BALANCE');
      }
      user.balance = 0;
      _appendTx(
        type: TxType.adjustmentReset,
        amount: before,
        fromAccount: user.accountNumber,
        fromName: user.fullName,
        note: cleanReason,
        createdAt: now,
      );
      _addNotification(
        user,
        'تصفير الرصيد',
        'تم تصفير رصيد محفظتك بقرار إداري. السبب: $cleanReason',
        tone: NotificationTone.error,
        at: now,
      );
      _logAdmin(admin, 'تصفير رصيد', user.accountNumber, '${user.fullName} • ${formatSdg(before)} SDG • السبب: $cleanReason');
      return user.snapshot();
    }

    final value = amount ?? 0;
    _validateAmount(value);
    if (mode == 'credit') {
      user.balance += value;
      _appendTx(
        type: TxType.adjustmentCredit,
        amount: value,
        toAccount: user.accountNumber,
        toName: user.fullName,
        note: cleanReason,
        createdAt: now,
      );
      _addNotification(
        user,
        'إيداع إداري',
        'أُضيف ${formatSdg(value)} SDG إلى رصيدك. السبب: $cleanReason',
        tone: NotificationTone.info,
        at: now,
      );
      _logAdmin(admin, 'شحن رصيد', user.accountNumber, '${user.fullName} • ${formatSdg(value)} SDG • السبب: $cleanReason');
      return user.snapshot();
    }
    if (mode == 'debit') {
      if (value > before) {
        throw const ApiException('المبلغ أكبر من رصيد المستخدم المتاح.', 'INSUFFICIENT_FUNDS');
      }
      user.balance -= value;
      _appendTx(
        type: TxType.adjustmentDebit,
        amount: value,
        fromAccount: user.accountNumber,
        fromName: user.fullName,
        note: cleanReason,
        createdAt: now,
      );
      _addNotification(
        user,
        'خصم إداري',
        'تم خصم ${formatSdg(value)} SDG من رصيدك. السبب: $cleanReason',
        tone: NotificationTone.error,
        at: now,
      );
      _logAdmin(admin, 'سحب من الرصيد', user.accountNumber, '${user.fullName} • ${formatSdg(value)} SDG • السبب: $cleanReason');
      return user.snapshot();
    }
    throw const ApiException('نوع الإجراء غير معروف.', 'INVALID_MODE');
  }

  User adminSetVip(String token, {required String accountNumber, required bool isVip}) {
    final admin = _requireAdmin(token);
    final user = _users[_accountByNumber[accountNumber]];
    if (user == null) {
      throw const ApiException('المستخدم غير موجود.', 'NOT_FOUND');
    }
    if (user.isVip == isVip) {
      return user.snapshot();
    }
    user.isVip = isVip;
    _addNotification(
      user,
      'تحديث عضوية VIP',
      isVip ? 'تم تفعيل عضوية VIP لحسابك. استمتع بأولوية المعالجة.' : 'تم إلغاء عضوية VIP عن حسابك.',
      tone: isVip ? NotificationTone.success : NotificationTone.info,
    );
    _logAdmin(
      admin,
      isVip ? 'تفعيل عضوية VIP' : 'إلغاء عضوية VIP',
      user.accountNumber,
      user.fullName,
    );
    return user.snapshot();
  }

  User adminSetStatus(String token, {required String accountNumber, required UserStatus status}) {
    final admin = _requireAdmin(token);
    final user = _users[_accountByNumber[accountNumber]];
    if (user == null) {
      throw const ApiException('المستخدم غير موجود.', 'NOT_FOUND');
    }
    if (user.status == status) {
      return user.snapshot();
    }
    user.status = status;
    _addNotification(
      user,
      'تحديث حالة الحساب',
      status == UserStatus.active
          ? 'تم تفعيل حسابك بالكامل. يمكنك إجراء العمليات المالية الآن.'
          : status == UserStatus.frozen
              ? 'تم تجميد حسابك مؤقتاً. يرجى التواصل مع خدمة العملاء.'
              : 'تم تقييد حسابك مؤقتاً. يمكنك تصفح المحفظة دون إجراء عمليات مالية.',
      tone: status == UserStatus.active ? NotificationTone.success : NotificationTone.error,
    );
    _logAdmin(
      admin,
      status == UserStatus.active
          ? 'تفعيل حساب'
          : status == UserStatus.frozen
              ? 'تجميد حساب'
              : 'تقييد حساب',
      user.accountNumber,
      '${user.fullName} • الحالة الجديدة: ${status.label}',
    );
    return user.snapshot();
  }

  String adminBackupJson(String token) {
    final admin = _requireAdmin(token);
    final data = <String, dynamic>{
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'exportedBy': admin.username,
      'users': _users.values
          .map((u) => {
                'id': u.id,
                'fullName': u.fullName,
                'phone': u.phone,
                'accountNumber': u.accountNumber,
                'balance': u.balance,
                'isVip': u.isVip,
                'welcomeBonusGranted': u.welcomeBonusGranted,
                'status': u.status.name,
                'createdAt': u.createdAt.toIso8601String(),
                'passwordSalt': u.passwordSalt,
                'passwordHash': u.passwordHash,
              })
          .toList(),
      'transactions': _transactions
          .map((t) => {
                'id': t.id,
                'reference': t.reference,
                'type': t.type.name,
                'amount': t.amount,
                'fromAccount': t.fromAccount,
                'fromName': t.fromName,
                'toAccount': t.toAccount,
                'toName': t.toName,
                'note': t.note,
                'requestId': t.requestId,
                'createdAt': t.createdAt.toIso8601String(),
              })
          .toList(),
      'requests': _requests
          .map((r) => {
                'id': r.id,
                'reference': r.reference,
                'type': r.type.name,
                'userId': r.userId,
                'userName': r.userName,
                'userAccount': r.userAccount,
                'amount': r.amount,
                'method': r.method,
                'externalRef': r.externalRef,
                'proof': r.proof,
                'status': r.status.name,
                'createdAt': r.createdAt.toIso8601String(),
                'decidedAt': r.decidedAt?.toIso8601String(),
                'decisionReason': r.decisionReason,
                'verifiedFunds': r.verifiedFunds,
              })
          .toList(),
      'notifications': _notifications
          .map((n) => {
                'id': n.id,
                'userId': n.userId,
                'title': n.title,
                'body': n.body,
                'createdAt': n.createdAt.toIso8601String(),
                'read': n.read,
                'tone': n.tone.name,
              })
          .toList(),
      'adminActivity': _activity
          .map((a) => {
                'id': a.id,
                'actor': a.actor,
                'action': a.action,
                'target': a.target,
                'details': a.details,
                'createdAt': a.createdAt.toIso8601String(),
              })
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
