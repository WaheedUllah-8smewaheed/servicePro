import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';

class RequestOtpUseCase {
  const RequestOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<String?>> call(String phone) async {
    final cleaned = phone.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (cleaned.isEmpty) {
      return const Error(ValidationFailure('Mobile number is required.'));
    }
    return _repository.requestOtp(cleaned);
  }
}
