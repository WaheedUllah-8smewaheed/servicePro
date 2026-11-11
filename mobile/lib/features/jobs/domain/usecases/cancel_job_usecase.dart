import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';

class CancelJobUseCase {
  const CancelJobUseCase(this._repository);

  final JobsRepository _repository;

  Future<Result<void>> call(int jobId) {
    return _repository.cancelJob(jobId);
  }
}
