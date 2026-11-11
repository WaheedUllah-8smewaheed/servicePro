// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_image_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$JobImageDtoImpl _$$JobImageDtoImplFromJson(Map<String, dynamic> json) =>
    _$JobImageDtoImpl(
      id: (json['id'] as num).toInt(),
      image: json['image'] as String,
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
    );

Map<String, dynamic> _$$JobImageDtoImplToJson(_$JobImageDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image': instance.image,
      'uploaded_at': instance.uploadedAt.toIso8601String(),
    };
