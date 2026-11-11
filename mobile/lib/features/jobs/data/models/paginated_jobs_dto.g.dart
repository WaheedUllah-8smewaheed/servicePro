// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_jobs_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PaginatedJobsDtoImpl _$$PaginatedJobsDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$PaginatedJobsDtoImpl(
      count: (json['count'] as num).toInt(),
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>?)
              ?.map((e) => JobDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$PaginatedJobsDtoImplToJson(
        _$PaginatedJobsDtoImpl instance) =>
    <String, dynamic>{
      'count': instance.count,
      'next': instance.next,
      'previous': instance.previous,
      'results': instance.results,
    };
