import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/jobs/data/models/job_dto.dart';
import 'package:mobile/features/jobs/domain/entities/paginated_jobs.dart';

part 'paginated_jobs_dto.freezed.dart';
part 'paginated_jobs_dto.g.dart';

@freezed
class PaginatedJobsDto with _$PaginatedJobsDto {
  const factory PaginatedJobsDto({
    required int count,
    String? next,
    String? previous,
    @Default([]) List<JobDto> results,
  }) = _PaginatedJobsDto;

  const PaginatedJobsDto._();

  factory PaginatedJobsDto.fromJson(Map<String, dynamic> json) =>
      _$PaginatedJobsDtoFromJson(json);

  PaginatedJobs toEntity() {
    return PaginatedJobs(
      count: count,
      hasNext: next != null && next!.isNotEmpty,
      results: results.map((e) => e.toEntity()).toList(),
    );
  }
}
