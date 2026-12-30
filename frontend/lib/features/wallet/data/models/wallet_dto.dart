import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';

part 'wallet_dto.freezed.dart';
part 'wallet_dto.g.dart';

double _toWalletDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

@freezed
class WalletTransactionDto with _$WalletTransactionDto {
  const factory WalletTransactionDto({
    required int id,
    required String type,
    @JsonKey(name: 'type_display') @Default('') String typeDisplay,
    @JsonKey(fromJson: _toWalletDouble) @Default(0.0) double amount,
    @JsonKey(name: 'balance_after', fromJson: _toWalletDouble)
    @Default(0.0)
    double balanceAfter,
    @Default('') String reference,
    @Default('') String note,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _WalletTransactionDto;

  const WalletTransactionDto._();

  factory WalletTransactionDto.fromJson(Map<String, dynamic> json) =>
      _$WalletTransactionDtoFromJson(json);

  WalletTransactionEntity toEntity() {
    return WalletTransactionEntity(
      id: id,
      type: TransactionType.fromString(type),
      typeDisplay: typeDisplay,
      amount: amount,
      balanceAfter: balanceAfter,
      reference: reference,
      note: note,
      createdAt: createdAt,
    );
  }
}

@freezed
class WalletDto with _$WalletDto {
  const factory WalletDto({
    required int id,
    @JsonKey(name: 'worker_name') @Default('') String workerName,
    @JsonKey(fromJson: _toWalletDouble) @Default(0.0) double balance,
    @Default([]) List<WalletTransactionDto> transactions,
  }) = _WalletDto;

  const WalletDto._();

  factory WalletDto.fromJson(Map<String, dynamic> json) =>
      _$WalletDtoFromJson(json);

  WalletEntity toEntity() {
    return WalletEntity(
      id: id,
      workerName: workerName,
      balance: balance,
      transactions: transactions.map((e) => e.toEntity()).toList(),
    );
  }
}
