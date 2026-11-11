import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';

class CompleteJobUseCase {
  const CompleteJobUseCase(this._repository);

  final JobsRepository _repository;

  Future<Result<void>> call(int jobId) {
    return _repository.completeJob(jobId);
  }
}
