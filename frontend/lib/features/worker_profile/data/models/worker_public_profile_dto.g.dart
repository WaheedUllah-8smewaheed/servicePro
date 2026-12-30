// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_public_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WorkerPublicProfileDtoImpl _$$WorkerPublicProfileDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$WorkerPublicProfileDtoImpl(
      id: (json['id'] as num).toInt(),
      workerId: (json['worker_id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      profilePhoto: json['profile_photo'] as String?,
      businessPhoto: json['business_photo'] as String?,
      bio: json['bio'] as String? ?? '',
      experienceYears: (json['experience_years'] as num?)?.toInt() ?? 0,
      tier: json['tier'] as String? ?? 'new',
      ratingAvg: json['rating_avg'] == null
          ? 0.0
          : _toPublicDouble(json['rating_avg']),
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      jobsCompleted: (json['jobs_completed'] as num?)?.toInt() ?? 0,
      isAvailable: json['is_available'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => CategoryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      areas: (json['areas'] as List<dynamic>?)
              ?.map((e) => AreaDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$WorkerPublicProfileDtoImplToJson(
        _$WorkerPublicProfileDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'worker_id': instance.workerId,
      'name': instance.name,
      'profile_photo': instance.profilePhoto,
      'business_photo': instance.businessPhoto,
      'bio': instance.bio,
      'experience_years': instance.experienceYears,
      'tier': instance.tier,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'jobs_completed': instance.jobsCompleted,
      'is_available': instance.isAvailable,
      'is_verified': instance.isVerified,
      'categories': instance.categories,
      'areas': instance.areas,
    };
