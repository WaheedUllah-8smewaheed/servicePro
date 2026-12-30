// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WorkerProfileDtoImpl _$$WorkerProfileDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$WorkerProfileDtoImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      experienceYears: (json['experience_years'] as num?)?.toInt() ?? 0,
      profilePhoto: json['profile_photo'] as String?,
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => CategoryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      areas: (json['areas'] as List<dynamic>?)
              ?.map((e) => AreaDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      cnicNumber: json['cnic_number'] as String? ?? '',
      cnicFront: json['cnic_front'] as String?,
      cnicBack: json['cnic_back'] as String?,
      businessPhoto: json['business_photo'] as String?,
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      rejectionReason: json['rejection_reason'] as String? ?? '',
      tier: json['tier'] as String? ?? 'new',
      ratingAvg:
          json['rating_avg'] == null ? 0.0 : _toDouble(json['rating_avg']),
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      jobsCompleted: (json['jobs_completed'] as num?)?.toInt() ?? 0,
      isAvailable: json['is_available'] as bool? ?? true,
    );

Map<String, dynamic> _$$WorkerProfileDtoImplToJson(
        _$WorkerProfileDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'bio': instance.bio,
      'experience_years': instance.experienceYears,
      'profile_photo': instance.profilePhoto,
      'categories': instance.categories,
      'areas': instance.areas,
      'cnic_number': instance.cnicNumber,
      'cnic_front': instance.cnicFront,
      'cnic_back': instance.cnicBack,
      'business_photo': instance.businessPhoto,
      'verification_status': instance.verificationStatus,
      'rejection_reason': instance.rejectionReason,
      'tier': instance.tier,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'jobs_completed': instance.jobsCompleted,
      'is_available': instance.isAvailable,
    };
