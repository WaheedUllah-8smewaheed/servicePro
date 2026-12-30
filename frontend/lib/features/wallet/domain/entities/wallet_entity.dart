import 'package:equatable/equatable.dart';

class WalletTopUpAccountEntity extends Equatable {
  const WalletTopUpAccountEntity({
    required this.id,
    required this.method,
    required this.methodDisplay,
    required this.accountTitle,
    required this.accountIdentifier,
    required this.bankName,
    required this.instructions,
  });

  final int id;
  final String method;
  final String methodDisplay;
  final String accountTitle;
  final String accountIdentifier;
  final String bankName;
  final String instructions;

  @override
  List<Object?> get props => [
        id,
        method,
        methodDisplay,
        accountTitle,
        accountIdentifier,
        bankName,
        instructions,
      ];
}

class WalletTopUpRequestEntity extends Equatable {
  const WalletTopUpRequestEntity({
    required this.id,
    required this.amount,
    required this.method,
    required this.methodDisplay,
    required this.accountTitle,
    required this.accountIdentifier,
    required this.submittedTxnId,
    required this.status,
    required this.reviewNote,
    required this.createdAt,
    required this.reviewedAt,
  });

  final int id;
  final double amount;
  final String method;
  final String methodDisplay;
  final String accountTitle;
  final String accountIdentifier;
  final String submittedTxnId;
  final String status;
  final String reviewNote;
  final DateTime createdAt;
  final DateTime? reviewedAt;

  @override
  List<Object?> get props => [
        id,
        amount,
        method,
        methodDisplay,
        accountTitle,
        accountIdentifier,
        submittedTxnId,
        status,
        reviewNote,
        createdAt,
        reviewedAt,
      ];
}

enum TransactionType {
  topup('topup'),
  bidFee('bid_fee'),
  commission('commission'),
  refund('refund'),
  bonus('bonus');

  const TransactionType(this.apiValue);
  final String apiValue;

  static TransactionType fromString(String value) {
    return switch (value.toLowerCase()) {
      'topup' => TransactionType.topup,
      'bid_fee' => TransactionType.bidFee,
      'commission' => TransactionType.commission,
      'refund' => TransactionType.refund,
      'bonus' => TransactionType.bonus,
      _ => TransactionType.topup,
    };
  }
}

class WalletTransactionEntity extends Equatable {
  const WalletTransactionEntity({
    required this.id,
    required this.type,
    required this.typeDisplay,
    required this.amount,
    required this.balanceAfter,
    required this.reference,
    required this.note,
    required this.createdAt,
  });

  final int id;
  final TransactionType type;
  final String typeDisplay;
  final double amount;
  final double balanceAfter;
  final String reference;
  final String note;
  final DateTime createdAt;

  bool get isCredit => amount >= 0;

  @override
  List<Object?> get props => [
        id,
        type,
        typeDisplay,
        amount,
        balanceAfter,
        reference,
        note,
        createdAt,
      ];
}

class WalletEntity extends Equatable {
  const WalletEntity({
    required this.id,
    required this.workerName,
    required this.balance,
    required this.transactions,
  });

  final int id;
  final String workerName;
  final double balance;
  final List<WalletTransactionEntity> transactions;

  @override
  List<Object?> get props => [id, workerName, balance, transactions];
}
