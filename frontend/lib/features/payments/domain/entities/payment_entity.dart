import 'package:equatable/equatable.dart';

class PaymentMethodEntity extends Equatable {
  const PaymentMethodEntity({
    required this.code,
    required this.name,
    required this.type,
    required this.enabled,
    required this.helperText,
  });

  final String code;
  final String name;
  final String type;
  final bool enabled;
  final String helperText;

  @override
  List<Object?> get props => [code, name, type, enabled, helperText];
}

class PaymentEntity extends Equatable {
  const PaymentEntity({
    required this.id,
    required this.jobId,
    required this.amount,
    required this.workerPayout,
    required this.method,
    required this.methodDisplay,
    required this.status,
    required this.statusDisplay,
    required this.referenceCode,
    required this.cashCustomerConfirmed,
    required this.cashWorkerConfirmed,
    this.failureReason = '',
  });

  final String id;
  final int jobId;
  final double amount;
  final double workerPayout;
  final String method;
  final String methodDisplay;
  final String status;
  final String statusDisplay;
  final String referenceCode;
  final String failureReason;
  final bool cashCustomerConfirmed;
  final bool cashWorkerConfirmed;

  bool get isCash => method == 'cash';
  bool get isFailed => status == 'failed';
  bool get needsRefresh =>
      status == 'initiated' ||
      status == 'awaiting_approval' ||
      status == 'awaiting_verification';

  @override
  List<Object?> get props => [
        id,
        jobId,
        amount,
        workerPayout,
        method,
        methodDisplay,
        status,
        statusDisplay,
        referenceCode,
        failureReason,
        cashCustomerConfirmed,
        cashWorkerConfirmed,
      ];
}

class PlatformAccountEntity extends Equatable {
  const PlatformAccountEntity({
    required this.accountTitle,
    required this.accountIdentifier,
    required this.bankName,
    required this.instructions,
  });

  final String accountTitle;
  final String accountIdentifier;
  final String bankName;
  final String instructions;

  @override
  List<Object?> get props =>
      [accountTitle, accountIdentifier, bankName, instructions];
}
