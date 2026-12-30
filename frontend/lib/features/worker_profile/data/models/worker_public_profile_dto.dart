import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/core/config/env.dart';
import 'package:mobile/features/catalog/data/models/area_dto.dart';
import 'package:mobile/features/catalog/data/models/category_dto.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';

part 'worker_public_profile_dto.freezed.dart';
part 'worker_public_profile_dto.g.dart';

double _toPublicDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

String? _resolvePublicMediaUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return '${Env.apiBaseUrl}${path.startsWith('/') ? '' : '/'}$path';
}

@freezed
class WorkerPublicProfileDto with _$WorkerPublicProfileDto {
  const factory WorkerPublicProfileDto({
    required int id,
    @JsonKey(name: 'worker_id') required int workerId,
    @Default('') String name,
    @JsonKey(name: 'profile_photo') String? profilePhoto,
    @JsonKey(name: 'business_photo') String? businessPhoto,
    @Default('') String bio,
    @JsonKey(name: 'experience_years') @Default(0) int experienceYears,
    @Default('new') String tier,
    @JsonKey(name: 'rating_avg', fromJson: _toPublicDouble)
    @Default(0.0)
    double ratingAvg,
    @JsonKey(name: 'rating_count') @Default(0) int ratingCount,
    @JsonKey(name: 'jobs_completed') @Default(0) int jobsCompleted,
    @JsonKey(name: 'is_available') @Default(true) bool isAvailable,
    @JsonKey(name: 'is_verified') @Default(false) bool isVerified,
    @Default([]) List<CategoryDto> categories,
    @Default([]) List<AreaDto> areas,
  }) = _WorkerPublicProfileDto;

  const WorkerPublicProfileDto._();

  factory WorkerPublicProfileDto.fromJson(Map<String, dynamic> json) =>
      _$WorkerPublicProfileDtoFromJson(json);

  WorkerPublicProfileEntity toEntity() {
    return WorkerPublicProfileEntity(
      id: id,
      workerId: workerId,
      name: name,
      profilePhotoUrl: _resolvePublicMediaUrl(profilePhoto),
      businessPhotoUrl: _resolvePublicMediaUrl(businessPhoto),
      bio: bio,
      experienceYears: experienceYears,
      tier: WorkerTier.fromString(tier),
      ratingAvg: ratingAvg,
      ratingCount: ratingCount,
      jobsCompleted: jobsCompleted,
      isAvailable: isAvailable,
      isVerified: isVerified,
      categories: categories.map((e) => e.toEntity()).toList(),
      areas: areas.map((e) => e.toEntity()).toList(),
    );
  }
}
