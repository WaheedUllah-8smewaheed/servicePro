// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$JobReviewSummaryDtoImpl _$$JobReviewSummaryDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$JobReviewSummaryDtoImpl(
      id: (json['id'] as num).toInt(),
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$JobReviewSummaryDtoImplToJson(
        _$JobReviewSummaryDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'rating': instance.rating,
      'comment': instance.comment,
      'created_at': instance.createdAt.toIso8601String(),
    };

_$JobDtoImpl _$$JobDtoImplFromJson(Map<String, dynamic> json) => _$JobDtoImpl(
      id: (json['id'] as num).toInt(),
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String?,
      category: CategoryDto.fromJson(json['category'] as Map<String, dynamic>),
      area: AreaDto.fromJson(json['area'] as Map<String, dynamic>),
      title: json['title'] as String,
      description: json['description'] as String,
      addressText: json['address_text'] as String,
      preferredTime: json['preferred_time'] as String? ?? '',
      budgetMin: _toNullableDouble(json['budget_min']),
      budgetMax: _toNullableDouble(json['budget_max']),
      status: json['status'] as String,
      offersCount: (json['offers_count'] as num?)?.toInt() ?? 0,
      acceptedOfferId: (json['accepted_offer_id'] as num?)?.toInt(),
      acceptedWorker: json['accepted_worker'] == null
          ? null
          : AcceptedWorkerDto.fromJson(
              json['accepted_worker'] as Map<String, dynamic>),
      review: json['review'] == null
          ? null
          : JobReviewSummaryDto.fromJson(
              json['review'] as Map<String, dynamic>),
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => JobImageDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );

Map<String, dynamic> _$$JobDtoImplToJson(_$JobDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customer_name': instance.customerName,
      'customer_phone': instance.customerPhone,
      'category': instance.category,
      'area': instance.area,
      'title': instance.title,
      'description': instance.description,
      'address_text': instance.addressText,
      'preferred_time': instance.preferredTime,
      'budget_min': instance.budgetMin,
      'budget_max': instance.budgetMax,
      'status': instance.status,
      'offers_count': instance.offersCount,
      'accepted_offer_id': instance.acceptedOfferId,
      'accepted_worker': instance.acceptedWorker,
      'review': instance.review,
      'images': instance.images,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'completed_at': instance.completedAt?.toIso8601String(),
    };
