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
      final digits = params.cnicNumber!.replaceAll(RegExp(r'[\s\-]'), '');
      if (digits.length != 13 || int.tryParse(digits) == null) {
        return const Error(
          ValidationFailure('CNIC number must contain 13 digits.'),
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
