// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'area_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AreaDtoImpl _$$AreaDtoImplFromJson(Map<String, dynamic> json) =>
    _$AreaDtoImpl(
      id: (json['id'] as num).toInt(),
      city: json['city'] as String,
      name: json['name'] as String,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$$AreaDtoImplToJson(_$AreaDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city': instance.city,
      'name': instance.name,
      'is_active': instance.isActive,
    };
