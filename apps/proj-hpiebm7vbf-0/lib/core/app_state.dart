import 'package:flutter/foundation.dart';

import 'backend.dart';
import 'models.dart';

enum AuthStage { onboarding, auth, adminLogin }

/// Client-side application state. Every balance, token and admin decision is
/// delegated to [Backend]; the UI only keeps the active session tokens.
class AppState extends ChangeNotifier {
  AppState({Backend? backend}) : _server = backend ?? Backend();

  final Backend _server;

  AuthStage stage = AuthStage.onboarding;
  bool authStartWithRegister = false;

  String? _token;
  String? _adminToken;
  AdminSession? _admin;

  String apiBaseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.soda-bank.sd/v1',
  );
  bool webhookEnabled = true;

  static const Duration _latency = Duration(milliseconds: 280);

  Future<T> _call<T>(
    T Function() body, {
    Duration delay = _latency,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final result = body();
    notifyListeners();
    return result;
  }

  bool get isLoggedIn => _token != null;
  bool get isAdminLoggedIn => _adminToken != null;
  AdminSession? get admin => _admin;
  String get adminName => _admin?.name ?? 'الإدارة';

  User? get user {
    final token = _token;
    if (token == null) return null;
    return _server.me(token);
  }

  List<WalletTransaction> get transactions {
    final token = _token;
    if (token == null) return const [];
    return _server.transactionsFor(token);
  }

  List<MoneyRequest> get depositRequests {
    final token = _token;
    if (token == null) return const [];
    return _server.requestsFor(token, MoneyRequestType.deposit);
  }

  List<MoneyRequest> get withdrawalRequests {
    final token = _token;
    if (token == null) return const [];
    return _server.requestsFor(token, MoneyRequestType.withdrawal);
  }

  List<AppNotification> get notifications {
    final token = _token;
    if (token == null) return const [];
    return _server.notificationsFor(token);
  }

  int get unreadNotifications {
    final token = _token;
    if (token == null) return 0;
    return _server.unreadNotificationCount(token);
  }

  WalletTransaction? transactionForRequest(String requestId) {
    for (final tx in transactions) {
      if (tx.requestId == requestId) return tx;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Navigation and session
  // ---------------------------------------------------------------------------

  void openAuth({bool register = false}) {
    authStartWithRegister = register;
    stage = AuthStage.auth;
    notifyListeners();
  }

  void backToOnboarding() {
    stage = AuthStage.onboarding;
    notifyListeners();
  }

  void openAdminLogin() {
    stage = AuthStage.adminLogin;
    notifyListeners();
  }

  void backToAuth() {
    stage = AuthStage.auth;
    notifyListeners();
  }

  Future<void> login({required String identifier, required String password}) async {
    await _call(() {
      _token = _server.login(identifier: identifier, password: password);
      _adminToken = null;
      _admin = null;
    });
  }

  Future<void> register({
    required String fullName,
    required String phone,
    required String password,
  }) async {
    await _call(() {
      _token = _server.register(
        fullName: fullName,
        phone: phone,
        password: password,
      );
      _adminToken = null;
      _admin = null;
    }, delay: const Duration(milliseconds: 420));
  }

  Future<void> adminLogin({required String username, required String password}) async {
    await _call(() {
      final token = _server.adminLogin(username: username, password: password);
      _adminToken = token;
      _admin = _server.adminSession(token);
      _token = null;
    });
  }

  void logout() {
    _token = null;
    stage = AuthStage.auth;
    authStartWithRegister = false;
    notifyListeners();
  }

  void adminLogout() {
    _adminToken = null;
    _admin = null;
    stage = AuthStage.onboarding;
    notifyListeners();
  }

  void refresh() => notifyListeners();

  // ---------------------------------------------------------------------------
  // User operations
  // ---------------------------------------------------------------------------

  Future<Recipient> lookupRecipient(String accountNumber) {
    return _call(() => _server.lookupRecipient(_token!, accountNumber));
  }

  Future<WalletTransaction> transfer({
    required String toAccount,
    required int amount,
    String? note,
  }) {
    return _call(() => _server.transfer(
          _token!,
          toAccount: toAccount,
          amount: amount,
          note: note,
        ));
  }

  Future<MoneyRequest> requestDeposit({
    required int amount,
    required String method,
    required String externalRef,
    required String proof,
  }) {
    return _call(() => _server.requestDeposit(
          _token!,
          amount: amount,
          method: method,
          externalRef: externalRef,
          proof: proof,
        ));
  }

  Future<MoneyRequest> requestWithdrawal({
    required int amount,
    required String method,
    required String destination,
  }) {
    return _call(() => _server.requestWithdrawal(
          _token!,
          amount: amount,
          method: method,
          destination: destination,
        ));
  }

  Future<void> updateProfile({required String fullName, required String phone}) async {
    await _call(() {
      _server.updateProfile(_token!, fullName: fullName, phone: phone);
    });
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _call(() {
      _server.changePassword(
        _token!,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    });
  }

  void markNotificationsRead() {
    final token = _token;
    if (token == null) return;
    _server.markNotificationsRead(token);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Admin operations
  // ---------------------------------------------------------------------------

  AdminStats? get adminStats {
    final token = _adminToken;
    if (token == null) return null;
    return _server.adminStats(token);
  }

  List<User> get adminUsers {
    final token = _adminToken;
    if (token == null) return const [];
    return _server.adminUsers(token);
  }

  List<WalletTransaction> get adminTransactions {
    final token = _adminToken;
    if (token == null) return const [];
    return _server.adminTransactions(token);
  }

  List<MoneyRequest> get adminRequests {
    final token = _adminToken;
    if (token == null) return const [];
    return _server.adminRequests(token);
  }

  List<AdminActivity> get adminActivity {
    final token = _adminToken;
    if (token == null) return const [];
    return _server.adminActivity(token);
  }

  Future<User> adminAdjustBalance({
    required String accountNumber,
    required String mode,
    int? amount,
    required String reason,
  }) {
    return _call(() => _server.adminAdjustBalance(
          _adminToken!,
          accountNumber: accountNumber,
          mode: mode,
          amount: amount,
          reason: reason,
        ));
  }

  Future<User> adminSetVip({required String accountNumber, required bool isVip}) {
    return _call(() => _server.adminSetVip(
          _adminToken!,
          accountNumber: accountNumber,
          isVip: isVip,
        ));
  }

  Future<User> adminSetStatus({
    required String accountNumber,
    required UserStatus status,
  }) {
    return _call(() => _server.adminSetStatus(
          _adminToken!,
          accountNumber: accountNumber,
          status: status,
        ));
  }

  Future<MoneyRequest> adminDecideDeposit({
    required String requestId,
    required bool approve,
    required bool verifiedFunds,
    String? note,
  }) {
    return _call(() => _server.adminDecideDeposit(
          _adminToken!,
          requestId: requestId,
          approve: approve,
          verifiedFunds: verifiedFunds,
          note: note,
        ));
  }

  Future<MoneyRequest> adminDecideWithdrawal({
    required String requestId,
    required bool approve,
    required bool verifiedFunds,
    String? note,
  }) {
    return _call(() => _server.adminDecideWithdrawal(
          _adminToken!,
          requestId: requestId,
          approve: approve,
          verifiedFunds: verifiedFunds,
          note: note,
        ));
  }

  Future<String> adminBackup() {
    return _call(
      () => _server.adminBackupJson(_adminToken!),
      delay: const Duration(milliseconds: 160),
    );
  }

  void updateApiSettings({required String baseUrl, required bool webhook}) {
    final normalized = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        !uri.host.contains('.')) {
      throw const ApiException(
        'رابط API يجب أن يكون رابطاً آمناً يبدأ بـ https وبنطاق صحيح.',
        'INVALID_URL',
      );
    }
    apiBaseUrl = normalized;
    webhookEnabled = webhook;
    notifyListeners();
  }
}
