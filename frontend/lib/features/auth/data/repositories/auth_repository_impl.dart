import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/error_mapper.dart';
import 'package:mobile/core/storage/secure_storage.dart';
import 'package:mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mobile/features/auth/domain/entities/auth_session.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService secureStorage,
  })  : _remoteDataSource = remoteDataSource,
        _secureStorage = secureStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorage;

  @override
  Future<Result<AuthSession>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final dto = await _remoteDataSource.signUpWithEmail(
        name: name,
        email: email,
        password: password,
        role: role.apiValue,
      );
      await _secureStorage.saveTokens(access: dto.access, refresh: dto.refresh);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<AuthSession>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final dto = await _remoteDataSource.loginWithEmail(
        email: email,
        password: password,
      );
      await _secureStorage.saveTokens(access: dto.access, refresh: dto.refresh);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<String?>> requestOtp(String phone) async {
    try {
      final devOtp = await _remoteDataSource.requestOtp(phone);
      return Success(devOtp);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<AuthSession>> verifyOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final dto = await _remoteDataSource.verifyOtp(phone: phone, code: code);
      await _secureStorage.saveTokens(access: dto.access, refresh: dto.refresh);
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<UserEntity?>> restoreSession() async {
    try {
      final access = await _secureStorage.getAccessToken();
      if (access == null || access.isEmpty) {
        return const Success(null);
      }
      final userDto = await _remoteDataSource.getCurrentUser();
      return Success(userDto.toEntity());
    } catch (e) {
      final failure = ErrorMapper.map(e);
      return Error(failure);
    }
  }

  @override
  Future<Result<UserEntity>> completeProfile({
    required String name,
    required UserRole role,
  }) async {
    try {
      final userDto = await _remoteDataSource.updateProfile(
        name: name,
        role: role.apiValue,
      );
      return Success(userDto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _secureStorage.clearTokens();
      return const Success(null);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
