import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/jobs/domain/entities/paginated_jobs.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';

class GetJobFeedUseCase {
  const GetJobFeedUseCase(this._repository);

  final JobsRepository _repository;

  Future<Result<PaginatedJobs>> call({int page = 1}) {
    return _repository.getJobFeed(page: page);
  }
}
