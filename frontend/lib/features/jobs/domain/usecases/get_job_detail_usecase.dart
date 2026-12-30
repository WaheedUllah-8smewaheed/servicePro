import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';

class GetJobDetailUseCase {
  const GetJobDetailUseCase(this._repository);

  final JobsRepository _repository;

  Future<Result<JobEntity>> call(int jobId) {
    return _repository.getJobDetail(jobId);
  }
}
