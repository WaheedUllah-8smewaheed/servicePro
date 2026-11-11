import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/domain/entities/paginated_jobs.dart';

class JobImageUpload {
  const JobImageUpload({
    required this.bytes,
    required this.filename,
  });

  final List<int> bytes;
  final String filename;
}

class CreateJobParams {
  const CreateJobParams({
    required this.categoryId,
    required this.areaId,
    required this.title,
    required this.description,
    required this.addressText,
    this.preferredTime = '',
    this.budgetMin,
    this.budgetMax,
    this.images = const [],
  });

  final int categoryId;
  final int areaId;
  final String title;
  final String description;
  final String addressText;
  final String preferredTime;
  final double? budgetMin;
  final double? budgetMax;
  final List<JobImageUpload> images;
}

abstract interface class JobsRepository {
  Future<Result<JobEntity>> createJob(
    CreateJobParams params, {
    void Function(int sent, int total)? onSendProgress,
  });

  Future<Result<PaginatedJobs>> getMyJobs({int page = 1});

  Future<Result<PaginatedJobs>> getJobFeed({int page = 1});

  Future<Result<JobEntity>> getJobDetail(int jobId);

  Future<Result<void>> cancelJob(int jobId);

  Future<Result<void>> startJob(int jobId);

  Future<Result<void>> completeJob(int jobId);
}
