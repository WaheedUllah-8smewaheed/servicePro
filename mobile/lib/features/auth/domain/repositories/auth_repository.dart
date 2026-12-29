import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/auth/domain/entities/auth_session.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';

abstract interface class AuthRepository {
  Future<Result<AuthSession>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });

  Future<Result<AuthSession>> loginWithEmail({
    required String email,
    required String password,
  });

  Future<Result<String?>> requestOtp(String phone);

  Future<Result<AuthSession>> verifyOtp({
    required String phone,
    required String code,
  });

  Future<Result<UserEntity?>> restoreSession();

  Future<Result<UserEntity>> completeProfile({
    required String name,
    required UserRole role,
  });

  Future<Result<void>> logout();
}
