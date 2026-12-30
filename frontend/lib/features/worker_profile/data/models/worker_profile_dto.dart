import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/core/config/env.dart';
import 'package:mobile/features/catalog/data/models/area_dto.dart';
import 'package:mobile/features/catalog/data/models/category_dto.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';

part 'worker_profile_dto.freezed.dart';
part 'worker_profile_dto.g.dart';

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

String? _resolveMediaUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return '${Env.apiBaseUrl}${path.startsWith('/') ? '' : '/'}$path';
}

@freezed
class WorkerProfileDto with _$WorkerProfileDto {
  const factory WorkerProfileDto({
    required int id,
    @Default('') String name,
    @Default('') String phone,
    @Default('') String bio,
    @JsonKey(name: 'experience_years') @Default(0) int experienceYears,
    @JsonKey(name: 'profile_photo') String? profilePhoto,
    @Default([]) List<CategoryDto> categories,
    @Default([]) List<AreaDto> areas,
    @JsonKey(name: 'cnic_number') @Default('') String cnicNumber,
    @JsonKey(name: 'cnic_front') String? cnicFront,
    @JsonKey(name: 'cnic_back') String? cnicBack,
    @JsonKey(name: 'business_photo') String? businessPhoto,
    @JsonKey(name: 'verification_status')
    @Default('pending')
    String verificationStatus,
    @JsonKey(name: 'rejection_reason') @Default('') String rejectionReason,
    @Default('new') String tier,
    @JsonKey(name: 'rating_avg', fromJson: _toDouble)
    @Default(0.0)
    double ratingAvg,
    @JsonKey(name: 'rating_count') @Default(0) int ratingCount,
    @JsonKey(name: 'jobs_completed') @Default(0) int jobsCompleted,
    @JsonKey(name: 'is_available') @Default(true) bool isAvailable,
  }) = _WorkerProfileDto;

  const WorkerProfileDto._();

  factory WorkerProfileDto.fromJson(Map<String, dynamic> json) =>
      _$WorkerProfileDtoFromJson(json);

  WorkerProfileEntity toEntity() {
    return WorkerProfileEntity(
      id: id,
      name: name,
      phone: phone,
      bio: bio,
      experienceYears: experienceYears,
      profilePhotoUrl: _resolveMediaUrl(profilePhoto),
      categories: categories.map((e) => e.toEntity()).toList(),
      areas: areas.map((e) => e.toEntity()).toList(),
      cnicNumber: cnicNumber,
      cnicFrontUrl: _resolveMediaUrl(cnicFront),
      cnicBackUrl: _resolveMediaUrl(cnicBack),
      businessPhotoUrl: _resolveMediaUrl(businessPhoto),
      verificationStatus: VerificationStatus.fromString(verificationStatus),
      rejectionReason: rejectionReason,
      tier: WorkerTier.fromString(tier),
      ratingAvg: ratingAvg,
      ratingCount: ratingCount,
      jobsCompleted: jobsCompleted,
      isAvailable: isAvailable,
    );
  }
}
