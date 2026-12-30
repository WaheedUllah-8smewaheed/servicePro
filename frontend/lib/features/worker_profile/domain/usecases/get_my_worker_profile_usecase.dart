import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/domain/repositories/worker_profile_repository.dart';

class GetMyWorkerProfileUseCase {
  const GetMyWorkerProfileUseCase(this._repository);

  final WorkerProfileRepository _repository;

  Future<Result<WorkerProfileEntity>> call() {
    return _repository.getMyProfile();
  }
}
