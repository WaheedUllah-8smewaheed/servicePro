import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/domain/repositories/worker_profile_repository.dart';

class UpdateWorkerProfileUseCase {
  const UpdateWorkerProfileUseCase(this._repository);

  final WorkerProfileRepository _repository;

  Future<Result<WorkerProfileEntity>> call(
    UpdateWorkerProfileParams params,
  ) async {
    if (params.cnicNumber != null && params.cnicNumber!.trim().isNotEmpty) {
      final cnic = params.cnicNumber!.trim();
      if (!RegExp(r'^(?:\d{13}|\d{5}-\d{7}-\d)$').hasMatch(cnic)) {
        return const Error(
          ValidationFailure('Enter a valid CNIC (e.g. 37405-1234567-1).'),
        );
      }
    }
    if (params.experienceYears != null && params.experienceYears! < 0) {
      return const Error(
        ValidationFailure('Experience years cannot be negative.'),
      );
    }
    return _repository.updateMyProfile(params);
  }
}
