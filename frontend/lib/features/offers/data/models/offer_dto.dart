import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/core/config/env.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';

part 'offer_dto.freezed.dart';
part 'offer_dto.g.dart';

double _toOfferDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

String? _resolveOfferPhoto(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return '${Env.apiBaseUrl}${path.startsWith('/') ? '' : '/'}$path';
}

@freezed
class OfferDto with _$OfferDto {
  const factory OfferDto({
    required int id,
    @JsonKey(name: 'job_id') required int jobId,
    @JsonKey(name: 'worker_id') required int workerId,
    @JsonKey(name: 'worker_name') @Default('') String workerName,
    @JsonKey(name: 'worker_phone') String? workerPhone,
    @JsonKey(name: 'worker_photo') String? workerPhoto,
    @JsonKey(name: 'worker_tier') @Default('new') String workerTier,
    @JsonKey(name: 'worker_rating_avg', fromJson: _toOfferDouble)
    @Default(0.0)
    double workerRatingAvg,
    @JsonKey(name: 'worker_rating_count') @Default(0) int workerRatingCount,
    @JsonKey(name: 'worker_jobs_completed') @Default(0) int workerJobsCompleted,
    @JsonKey(fromJson: _toOfferDouble) @Default(0.0) double price,
    @JsonKey(name: 'eta_text') @Default('') String etaText,
    @Default('') String message,
    @Default('pending') String status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _OfferDto;

  const OfferDto._();

  factory OfferDto.fromJson(Map<String, dynamic> json) =>
      _$OfferDtoFromJson(json);

  OfferEntity toEntity() {
    return OfferEntity(
      id: id,
      jobId: jobId,
      workerId: workerId,
      workerName: workerName,
      workerPhone: workerPhone,
      workerPhotoUrl: _resolveOfferPhoto(workerPhoto),
      workerTier: workerTier,
      workerRatingAvg: workerRatingAvg,
      workerRatingCount: workerRatingCount,
      workerJobsCompleted: workerJobsCompleted,
      price: price,
      etaText: etaText,
      message: message,
      status: OfferStatus.fromString(status),
      createdAt: createdAt,
    );
  }
}

@freezed
class MyOfferDto with _$MyOfferDto {
  const factory MyOfferDto({
    required int id,
    @JsonKey(name: 'job_id') required int jobId,
    @JsonKey(name: 'job_title') @Default('') String jobTitle,
    @JsonKey(name: 'job_status') @Default('posted') String jobStatus,
    @JsonKey(name: 'job_category') @Default('') String jobCategory,
    @JsonKey(name: 'job_area') @Default('') String jobArea,
    @JsonKey(name: 'customer_name') @Default('') String customerName,
    @JsonKey(name: 'customer_phone') String? customerPhone,
    @JsonKey(fromJson: _toOfferDouble) @Default(0.0) double price,
    @JsonKey(name: 'eta_text') @Default('') String etaText,
    @Default('') String message,
    @Default('pending') String status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _MyOfferDto;

  const MyOfferDto._();

  factory MyOfferDto.fromJson(Map<String, dynamic> json) =>
      _$MyOfferDtoFromJson(json);

  MyOfferEntity toEntity() {
    return MyOfferEntity(
      id: id,
      jobId: jobId,
      jobTitle: jobTitle,
      jobStatus: JobStatus.fromString(jobStatus),
      jobCategory: jobCategory,
      jobArea: jobArea,
      customerName: customerName,
      customerPhone: customerPhone,
      price: price,
      etaText: etaText,
      message: message,
      status: OfferStatus.fromString(status),
      createdAt: createdAt,
    );
  }
}

@freezed
class PaginatedMyOffersDto with _$PaginatedMyOffersDto {
  const factory PaginatedMyOffersDto({
    required int count,
    String? next,
    String? previous,
    @Default([]) List<MyOfferDto> results,
  }) = _PaginatedMyOffersDto;

  const PaginatedMyOffersDto._();

  factory PaginatedMyOffersDto.fromJson(Map<String, dynamic> json) =>
      _$PaginatedMyOffersDtoFromJson(json);

  PaginatedMyOffers toEntity() {
    return PaginatedMyOffers(
      count: count,
      hasNext: next != null && next!.isNotEmpty,
      results: results.map((e) => e.toEntity()).toList(),
    );
  }
}
