import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/catalog/data/models/area_dto.dart';
import 'package:mobile/features/catalog/data/models/category_dto.dart';
import 'package:mobile/features/jobs/data/models/accepted_worker_dto.dart';
import 'package:mobile/features/jobs/data/models/job_image_dto.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';

part 'job_dto.freezed.dart';
part 'job_dto.g.dart';

double? _toNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

@freezed
class JobReviewSummaryDto with _$JobReviewSummaryDto {
  const factory JobReviewSummaryDto({
    required int id,
    required int rating,
    @Default('') String comment,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _JobReviewSummaryDto;

  const JobReviewSummaryDto._();

  factory JobReviewSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$JobReviewSummaryDtoFromJson(json);

  JobReviewSummaryEntity toEntity() {
    return JobReviewSummaryEntity(
      id: id,
      rating: rating,
      comment: comment,
      createdAt: createdAt,
    );
  }
}

@freezed
class JobDto with _$JobDto {
  const factory JobDto({
    required int id,
    @JsonKey(name: 'customer_name') @Default('') String customerName,
    @JsonKey(name: 'customer_phone') String? customerPhone,
    required CategoryDto category,
    required AreaDto area,
    required String title,
    required String description,
    @JsonKey(name: 'address_text') required String addressText,
    @JsonKey(name: 'preferred_time') @Default('') String preferredTime,
    @JsonKey(name: 'budget_min', fromJson: _toNullableDouble) double? budgetMin,
    @JsonKey(name: 'budget_max', fromJson: _toNullableDouble) double? budgetMax,
    required String status,
    @JsonKey(name: 'offers_count') @Default(0) int offersCount,
    @JsonKey(name: 'accepted_offer_id') int? acceptedOfferId,
    @JsonKey(name: 'accepted_worker') AcceptedWorkerDto? acceptedWorker,
    JobReviewSummaryDto? review,
    @Default([]) List<JobImageDto> images,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
  }) = _JobDto;

  const JobDto._();

  factory JobDto.fromJson(Map<String, dynamic> json) => _$JobDtoFromJson(json);

  JobEntity toEntity() {
    return JobEntity(
      id: id,
      customerName: customerName,
      customerPhone: customerPhone,
      category: category.toEntity(),
      area: area.toEntity(),
      title: title,
      description: description,
      addressText: addressText,
      preferredTime: preferredTime,
      budgetMin: budgetMin,
      budgetMax: budgetMax,
      status: JobStatus.fromString(status),
      offersCount: offersCount,
      acceptedOfferId: acceptedOfferId,
      acceptedWorker: acceptedWorker?.toEntity(),
      review: review?.toEntity(),
      images: images.map((e) => e.toEntity()).toList(),
      createdAt: createdAt,
      updatedAt: updatedAt,
      completedAt: completedAt,
    );
  }
}
