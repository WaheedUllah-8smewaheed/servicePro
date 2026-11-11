// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OfferDtoImpl _$$OfferDtoImplFromJson(Map<String, dynamic> json) =>
    _$OfferDtoImpl(
      id: (json['id'] as num).toInt(),
      jobId: (json['job_id'] as num).toInt(),
      workerId: (json['worker_id'] as num).toInt(),
      workerName: json['worker_name'] as String? ?? '',
      workerPhone: json['worker_phone'] as String?,
      workerPhoto: json['worker_photo'] as String?,
      workerTier: json['worker_tier'] as String? ?? 'new',
      workerRatingAvg: json['worker_rating_avg'] == null
          ? 0.0
          : _toOfferDouble(json['worker_rating_avg']),
      workerRatingCount: (json['worker_rating_count'] as num?)?.toInt() ?? 0,
      workerJobsCompleted:
          (json['worker_jobs_completed'] as num?)?.toInt() ?? 0,
      price: json['price'] == null ? 0.0 : _toOfferDouble(json['price']),
      etaText: json['eta_text'] as String? ?? '',
      message: json['message'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$OfferDtoImplToJson(_$OfferDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'job_id': instance.jobId,
      'worker_id': instance.workerId,
      'worker_name': instance.workerName,
      'worker_phone': instance.workerPhone,
      'worker_photo': instance.workerPhoto,
      'worker_tier': instance.workerTier,
      'worker_rating_avg': instance.workerRatingAvg,
      'worker_rating_count': instance.workerRatingCount,
      'worker_jobs_completed': instance.workerJobsCompleted,
      'price': instance.price,
      'eta_text': instance.etaText,
      'message': instance.message,
      'status': instance.status,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$MyOfferDtoImpl _$$MyOfferDtoImplFromJson(Map<String, dynamic> json) =>
    _$MyOfferDtoImpl(
      id: (json['id'] as num).toInt(),
      jobId: (json['job_id'] as num).toInt(),
      jobTitle: json['job_title'] as String? ?? '',
      jobStatus: json['job_status'] as String? ?? 'posted',
      jobCategory: json['job_category'] as String? ?? '',
      jobArea: json['job_area'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String?,
      price: json['price'] == null ? 0.0 : _toOfferDouble(json['price']),
      etaText: json['eta_text'] as String? ?? '',
      message: json['message'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$MyOfferDtoImplToJson(_$MyOfferDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'job_id': instance.jobId,
      'job_title': instance.jobTitle,
      'job_status': instance.jobStatus,
      'job_category': instance.jobCategory,
      'job_area': instance.jobArea,
      'customer_name': instance.customerName,
      'customer_phone': instance.customerPhone,
      'price': instance.price,
      'eta_text': instance.etaText,
      'message': instance.message,
      'status': instance.status,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$PaginatedMyOffersDtoImpl _$$PaginatedMyOffersDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$PaginatedMyOffersDtoImpl(
      count: (json['count'] as num).toInt(),
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>?)
              ?.map((e) => MyOfferDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$PaginatedMyOffersDtoImplToJson(
        _$PaginatedMyOffersDtoImpl instance) =>
    <String, dynamic>{
      'count': instance.count,
      'next': instance.next,
      'previous': instance.previous,
      'results': instance.results,
    };
