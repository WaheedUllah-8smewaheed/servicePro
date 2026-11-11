// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WalletTransactionDtoImpl _$$WalletTransactionDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$WalletTransactionDtoImpl(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      typeDisplay: json['type_display'] as String? ?? '',
      amount: json['amount'] == null ? 0.0 : _toWalletDouble(json['amount']),
      balanceAfter: json['balance_after'] == null
          ? 0.0
          : _toWalletDouble(json['balance_after']),
      reference: json['reference'] as String? ?? '',
      note: json['note'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$WalletTransactionDtoImplToJson(
        _$WalletTransactionDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'type_display': instance.typeDisplay,
      'amount': instance.amount,
      'balance_after': instance.balanceAfter,
      'reference': instance.reference,
      'note': instance.note,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$WalletDtoImpl _$$WalletDtoImplFromJson(Map<String, dynamic> json) =>
    _$WalletDtoImpl(
      id: (json['id'] as num).toInt(),
      workerName: json['worker_name'] as String? ?? '',
      balance: json['balance'] == null ? 0.0 : _toWalletDouble(json['balance']),
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((e) =>
                  WalletTransactionDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$WalletDtoImplToJson(_$WalletDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'worker_name': instance.workerName,
      'balance': instance.balance,
      'transactions': instance.transactions,
    };
