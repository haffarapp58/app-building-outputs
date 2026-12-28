enum UserStatus { active, frozen, restricted }

extension UserStatusX on UserStatus {
  String get label {
    switch (this) {
      case UserStatus.active:
        return 'نشط';
      case UserStatus.frozen:
        return 'مجمد';
      case UserStatus.restricted:
        return 'مقيّد';
    }
  }
}

enum TxType {
  welcomeBonus,
  deposit,
  transfer,
  withdrawal,
  adjustmentCredit,
  adjustmentDebit,
  adjustmentReset,
}

enum RequestStatus { pending, approved, rejected }

extension RequestStatusX on RequestStatus {
  String get label {
    switch (this) {
      case RequestStatus.pending:
        return 'قيد المراجعة';
      case RequestStatus.approved:
        return 'مقبول';
      case RequestStatus.rejected:
        return 'مرفوض';
    }
  }
}

enum MoneyRequestType { deposit, withdrawal }

extension MoneyRequestTypeX on MoneyRequestType {
  String get label => this == MoneyRequestType.deposit ? 'إيداع' : 'سحب';
}

enum NotificationTone { info, success, error }

class ApiException implements Exception {
  final String message;
  final String code;

  const ApiException(this.message, [this.code = 'ERROR']);

  @override
  String toString() => message;
}

class User {
  final String id;
  final String fullName;
  final String phone;
  final String accountNumber;
  final int balance;
  final bool isVip;
  final bool welcomeBonusGranted;
  final UserStatus status;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.accountNumber,
    required this.balance,
    required this.isVip,
    required this.welcomeBonusGranted,
    required this.status,
    required this.createdAt,
  });

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? fullName : parts.first;
  }
}

class Recipient {
  final String accountNumber;
  final String fullName;
  final bool isVip;
  final UserStatus status;

  const Recipient({
    required this.accountNumber,
    required this.fullName,
    required this.isVip,
    required this.status,
  });
}

class WalletTransaction {
  final String id;
  final String reference;
  final TxType type;
  final int amount;
  final String? fromAccount;
  final String? fromName;
  final String? toAccount;
  final String? toName;
  final String? note;
  final String? requestId;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.reference,
    required this.type,
    required this.amount,
    this.fromAccount,
    this.fromName,
    this.toAccount,
    this.toName,
    this.note,
    this.requestId,
    required this.createdAt,
  });

  bool involves(String account) =>
      fromAccount == account || toAccount == account;

  bool isIncomingFor(String account) => toAccount == account;

  int signedAmountFor(String account) =>
      isIncomingFor(account) ? amount : -amount;
}

class MoneyRequest {
  final String id;
  final String reference;
  final MoneyRequestType type;
  final String userId;
  final String userName;
  final String userAccount;
  final int amount;
  final String method;
  final String externalRef;
  final String proof;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime? decidedAt;
  final String? decisionReason;
  final bool verifiedFunds;

  const MoneyRequest({
    required this.id,
    required this.reference,
    required this.type,
    required this.userId,
    required this.userName,
    required this.userAccount,
    required this.amount,
    required this.method,
    required this.externalRef,
    required this.proof,
    required this.status,
    required this.createdAt,
    this.decidedAt,
    this.decisionReason,
    this.verifiedFunds = false,
  });

  MoneyRequest copyWith({
    RequestStatus? status,
    DateTime? decidedAt,
    String? decisionReason,
    bool? verifiedFunds,
  }) {
    return MoneyRequest(
      id: id,
      reference: reference,
      type: type,
      userId: userId,
      userName: userName,
      userAccount: userAccount,
      amount: amount,
      method: method,
      externalRef: externalRef,
      proof: proof,
      status: status ?? this.status,
      createdAt: createdAt,
      decidedAt: decidedAt ?? this.decidedAt,
      decisionReason: decisionReason ?? this.decisionReason,
      verifiedFunds: verifiedFunds ?? this.verifiedFunds,
    );
  }
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  final NotificationTone tone;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
    required this.tone,
  });
}

class AdminActivity {
  final String id;
  final String actor;
  final String action;
  final String target;
  final String details;
  final DateTime createdAt;

  const AdminActivity({
    required this.id,
    required this.actor,
    required this.action,
    required this.target,
    required this.details,
    required this.createdAt,
  });
}

class AdminStats {
  final int totalUsers;
  final int activeUsers;
  final int frozenUsers;
  final int restrictedUsers;
  final int vipUsers;
  final int totalBalance;
  final int pendingDeposits;
  final int pendingDepositAmount;
  final int pendingWithdrawals;
  final int pendingWithdrawalAmount;
  final int transferCount;
  final int transferVolume;
  final int approvedDeposits;
  final int approvedDepositVolume;
  final int todayTransactions;

  const AdminStats({
    required this.totalUsers,
    required this.activeUsers,
    required this.frozenUsers,
    required this.restrictedUsers,
    required this.vipUsers,
    required this.totalBalance,
    required this.pendingDeposits,
    required this.pendingDepositAmount,
    required this.pendingWithdrawals,
    required this.pendingWithdrawalAmount,
    required this.transferCount,
    required this.transferVolume,
    required this.approvedDeposits,
    required this.approvedDepositVolume,
    required this.todayTransactions,
  });

  int get pendingTotal => pendingDeposits + pendingWithdrawals;
}

class AdminSession {
  final String name;
  final String username;

  const AdminSession({required this.name, required this.username});
}
