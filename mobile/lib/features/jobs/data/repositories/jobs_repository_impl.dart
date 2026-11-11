import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/error_mapper.dart';
import 'package:mobile/features/jobs/data/datasources/jobs_remote_datasource.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/domain/entities/paginated_jobs.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';

class JobsRepositoryImpl implements JobsRepository {
  const JobsRepositoryImpl(this._remoteDataSource);

  final JobsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<JobEntity>> createJob(
    CreateJobParams params, {
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      final dto = await _remoteDataSource.createJob(
        params,
        onSendProgress: onSendProgress,
      );
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<PaginatedJobs>> getMyJobs({int page = 1}) async {
    try {
      final dto = await _remoteDataSource.getMyJobs(page: page);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<PaginatedJobs>> getJobFeed({int page = 1}) async {
    try {
      final dto = await _remoteDataSource.getJobFeed(page: page);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<JobEntity>> getJobDetail(int jobId) async {
    try {
      final dto = await _remoteDataSource.getJobDetail(jobId);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<void>> cancelJob(int jobId) async {
    try {
      await _remoteDataSource.cancelJob(jobId);
      return const Success(null);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<void>> startJob(int jobId) async {
    try {
      await _remoteDataSource.startJob(jobId);
      return const Success(null);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<void>> completeJob(int jobId) async {
    try {
      await _remoteDataSource.completeJob(jobId);
      return const Success(null);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
