import 'package:equatable/equatable.dart';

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
