import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/storage/secure_storage.dart';
import 'package:mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/entities/auth_session.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:mobile/features/auth/domain/usecases/logout_usecase.dart';
import 'package:mobile/features/auth/domain/usecases/request_otp_usecase.dart';
import 'package:mobile/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:mobile/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

@riverpod
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  final dio = ref.watch(dioProvider);
  return AuthRemoteDataSourceImpl(dio);
}

@riverpod
AuthRepository authRepository(Ref ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthRepositoryImpl(
    remoteDataSource: remoteDataSource,
    secureStorage: secureStorage,
  );
}

@riverpod
RequestOtpUseCase requestOtpUseCase(Ref ref) {
  return RequestOtpUseCase(ref.watch(authRepositoryProvider));
}

@riverpod
VerifyOtpUseCase verifyOtpUseCase(Ref ref) {
  return VerifyOtpUseCase(ref.watch(authRepositoryProvider));
}

@riverpod
RestoreSessionUseCase restoreSessionUseCase(Ref ref) {
  return RestoreSessionUseCase(ref.watch(authRepositoryProvider));
}

@riverpod
CompleteProfileUseCase completeProfileUseCase(Ref ref) {
  return CompleteProfileUseCase(ref.watch(authRepositoryProvider));
}

@riverpod
LogoutUseCase logoutUseCase(Ref ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
}

@riverpod
class AuthController extends _$AuthController {
  bool _isRestoringSession = false;

  @override
  FutureOr<void> build() {
    // Splash starts restoration via `read`, so retain this controller beyond
    // its initial frame while it coordinates app-wide authentication state.
    ref.keepAlive();
  }

  Future<void> restoreSession() async {
    // Collapse duplicate calls so a rebuild or router refresh cannot update
    // the same async state twice.
    if (_isRestoringSession) return;

    _isRestoringSession = true;
    state = const AsyncLoading();
    try {
      final result = await ref.read(restoreSessionUseCaseProvider).call();
      switch (result) {
        case Success(:final data):
          if (data == null) {
            ref.read(authStateProvider.notifier).setUnauthenticated();
          } else {
            ref.read(authStateProvider.notifier).setAuthenticated(
                  role: data.role.apiValue,
                  userId: data.id,
                  name: data.name,
                  phone: data.phone,
                  needsOnboarding: data.needsOnboarding,
                );
          }
          state = const AsyncData(null);
        case Error():
          await ref.read(logoutUseCaseProvider).call();
          ref.read(authStateProvider.notifier).setUnauthenticated();
          state = const AsyncData(null);
      }
    } finally {
      _isRestoringSession = false;
    }
  }

  Future<Result<String?>> requestOtp(String phone) async {
    state = const AsyncLoading();
    final result = await ref.read(requestOtpUseCaseProvider).call(phone);
    state = const AsyncData(null);
    return result;
  }

  Future<Result<AuthSession>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(authRepositoryProvider).signUpWithEmail(
          name: name,
          email: email,
          password: password,
          role: role,
        );
    _setEmailAuthState(result);
    state = const AsyncData(null);
    return result;
  }

  Future<Result<AuthSession>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(authRepositoryProvider).loginWithEmail(
          email: email,
          password: password,
        );
    _setEmailAuthState(result);
    state = const AsyncData(null);
    return result;
  }

  void _setEmailAuthState(Result<AuthSession> result) {
    switch (result) {
      case Success(:final data):
        ref.read(authStateProvider.notifier).setAuthenticated(
              role: data.user.role.apiValue,
              userId: data.user.id,
              name: data.user.name,
              phone: data.user.phone,
              needsOnboarding: false,
            );
      case Error():
        break;
    }
  }

  Future<Result<AuthSession>> verifyOtp({
    required String phone,
    required String code,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(verifyOtpUseCaseProvider).call(
          phone: phone,
          code: code,
        );
    switch (result) {
      case Success(:final data):
        ref.read(authStateProvider.notifier).setAuthenticated(
              role: data.user.role.apiValue,
              userId: data.user.id,
              name: data.user.name,
              phone: data.user.phone,
              needsOnboarding: data.requiresProfileSetup,
            );
      case Error():
        break;
    }
    state = const AsyncData(null);
    return result;
  }

  Future<Result<UserEntity>> completeProfile({
    required String name,
    required UserRole role,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(completeProfileUseCaseProvider).call(
          name: name,
          role: role,
        );
    switch (result) {
      case Success(:final data):
        ref.read(authStateProvider.notifier).setAuthenticated(
              role: data.role.apiValue,
              userId: data.id,
              name: data.name,
              phone: data.phone,
              needsOnboarding: false,
            );
      case Error():
        break;
    }
    state = const AsyncData(null);
    return result;
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await ref.read(logoutUseCaseProvider).call();
    ref.read(authStateProvider.notifier).setUnauthenticated();
    state = const AsyncData(null);
  }
}
