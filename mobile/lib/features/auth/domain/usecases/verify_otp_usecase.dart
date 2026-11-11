import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/auth/domain/entities/auth_session.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';

class VerifyOtpUseCase {
  const VerifyOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSession>> call({
    required String phone,
    required String code,
  }) async {
    final cleanedPhone = phone.trim().replaceAll(RegExp(r'[\s\-]'), '');
    final cleanedCode = code.trim();
    if (cleanedCode.length != 6 || int.tryParse(cleanedCode) == null) {
      return const Error(
          ValidationFailure('Please enter a valid 6-digit code.'));
    }
    return _repository.verifyOtp(phone: cleanedPhone, code: cleanedCode);
  }
}
