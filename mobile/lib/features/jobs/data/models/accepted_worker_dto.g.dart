// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accepted_worker_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AcceptedWorkerDtoImpl _$$AcceptedWorkerDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$AcceptedWorkerDtoImpl(
      workerId: (json['worker_id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      tier: json['tier'] as String? ?? 'new',
      ratingAvg:
          json['rating_avg'] == null ? 0.0 : _toDouble(json['rating_avg']),
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      agreedPrice:
          json['agreed_price'] == null ? 0.0 : _toDouble(json['agreed_price']),
      etaText: json['eta_text'] as String? ?? '',
    );

Map<String, dynamic> _$$AcceptedWorkerDtoImplToJson(
        _$AcceptedWorkerDtoImpl instance) =>
    <String, dynamic>{
      'worker_id': instance.workerId,
      'name': instance.name,
      'phone': instance.phone,
      'tier': instance.tier,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'agreed_price': instance.agreedPrice,
      'eta_text': instance.etaText,
    };
