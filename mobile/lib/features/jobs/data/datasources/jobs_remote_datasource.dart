import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/jobs/data/models/job_dto.dart';
import 'package:mobile/features/jobs/data/models/paginated_jobs_dto.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';

abstract interface class JobsRemoteDataSource {
  Future<JobDto> createJob(
    CreateJobParams params, {
    void Function(int sent, int total)? onSendProgress,
  });

  Future<PaginatedJobsDto> getMyJobs({int page = 1});

  Future<PaginatedJobsDto> getJobFeed({int page = 1});

  Future<JobDto> getJobDetail(int jobId);

  Future<void> cancelJob(int jobId);

  Future<void> startJob(int jobId);

  Future<void> completeJob(int jobId);
}

class JobsRemoteDataSourceImpl implements JobsRemoteDataSource {
  const JobsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<JobDto> createJob(
    CreateJobParams params, {
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formMap = <String, dynamic>{
      'category': params.categoryId,
      'area': params.areaId,
      'title': params.title,
      'description': params.description,
      'address_text': params.addressText,
      if (params.preferredTime.isNotEmpty)
        'preferred_time': params.preferredTime,
      if (params.budgetMin != null)
        'budget_min': params.budgetMin!.toStringAsFixed(2),
      if (params.budgetMax != null)
        'budget_max': params.budgetMax!.toStringAsFixed(2),
    };

    final formData = FormData.fromMap(formMap);

    for (final img in params.images) {
      formData.files.add(
        MapEntry(
          'images',
          MultipartFile.fromBytes(
            img.bytes,
            filename: img.filename,
          ),
        ),
      );
    }

    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.jobs,
      data: formData,
      onSendProgress: onSendProgress,
    );

    final jobJson = response.data!['job'] as Map<String, dynamic>;
    return JobDto.fromJson(jobJson);
  }

  @override
  Future<PaginatedJobsDto> getMyJobs({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.myJobs,
      queryParameters: {'page': page},
    );
    return PaginatedJobsDto.fromJson(response.data!);
  }

  @override
  Future<PaginatedJobsDto> getJobFeed({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.jobFeed,
      queryParameters: {'page': page},
    );
    return PaginatedJobsDto.fromJson(response.data!);
  }

  @override
  Future<JobDto> getJobDetail(int jobId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.jobDetail(jobId),
    );
    final jobJson = response.data!['job'] as Map<String, dynamic>;
    return JobDto.fromJson(jobJson);
  }

  @override
  Future<void> cancelJob(int jobId) async {
    await _dio.post<Map<String, dynamic>>(ApiEndpoints.jobCancel(jobId));
  }

  @override
  Future<void> startJob(int jobId) async {
    await _dio.post<Map<String, dynamic>>(ApiEndpoints.jobStart(jobId));
  }

  @override
  Future<void> completeJob(int jobId) async {
    await _dio.post<Map<String, dynamic>>(ApiEndpoints.jobComplete(jobId));
  }
}
