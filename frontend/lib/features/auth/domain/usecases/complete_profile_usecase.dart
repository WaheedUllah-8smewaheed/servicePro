import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';

class CompleteProfileUseCase {
  const CompleteProfileUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity>> call({
    required String name,
    required UserRole role,
  }) async {
    final cleanedName = name.trim();
    if (cleanedName.isEmpty) {
      return const Error(ValidationFailure('Full name is required.'));
    }
    if (role == UserRole.admin) {
      return const Error(ValidationFailure('Invalid role selection.'));
    }
    return _repository.completeProfile(name: cleanedName, role: role);
  }
}
