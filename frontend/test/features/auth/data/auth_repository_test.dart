import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/storage/secure_storage.dart';
import 'package:mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mobile/features/auth/data/models/auth_response_dto.dart';
import 'package:mobile/features/auth/data/models/user_dto.dart';
import 'package:mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late MockAuthRemoteDataSource mockRemote;
  late MockSecureStorageService mockStorage;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockRemote = MockAuthRemoteDataSource();
    mockStorage = MockSecureStorageService();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemote,
      secureStorage: mockStorage,
    );
  });

  test('verifyOtp saves tokens to secure storage and returns AuthSession',
      () async {
    final userDto = UserDto(
      id: 1,
      phone: '03001111111',
      name: 'Ali Ahmed',
      role: 'customer',
      isActive: true,
      createdAt: DateTime(2026, 11, 10),
    );
    final authResponse = AuthResponseDto(
      access: 'access_jwt',
      refresh: 'refresh_jwt',
      user: userDto,
      isNewUser: false,
    );

    when(() => mockRemote.verifyOtp(phone: '03001111111', code: '123456'))
        .thenAnswer((_) async => authResponse);
    when(() => mockStorage.saveTokens(
        access: 'access_jwt', refresh: 'refresh_jwt')).thenAnswer((_) async {});

    final result =
        await repository.verifyOtp(phone: '03001111111', code: '123456');

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull?.user.role, UserRole.customer);
    expect(result.dataOrNull?.isNewUser, isFalse);
    verify(() => mockStorage.saveTokens(
        access: 'access_jwt', refresh: 'refresh_jwt')).called(1);
  });

  test('verifyOtp maps DioException 400 to ValidationFailure', () async {
    when(() => mockRemote.verifyOtp(phone: '03001111111', code: '000000'))
        .thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/api/v1/auth/verify-otp/'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/api/v1/auth/verify-otp/'),
          statusCode: 400,
          data: {
            'success': false,
            'error': {'message': 'Incorrect OTP code.'},
          },
        ),
      ),
    );

    final result =
        await repository.verifyOtp(phone: '03001111111', code: '000000');

    expect(result, isA<Error<dynamic>>());
    expect(result.failureOrNull, isA<ValidationFailure>());
    expect(result.failureOrNull?.message, 'Incorrect OTP code.');
  });

  test('restoreSession returns null when no access token exists', () async {
    when(() => mockStorage.getAccessToken()).thenAnswer((_) async => null);

    final result = await repository.restoreSession();

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull, isNull);
    verifyNever(() => mockRemote.getCurrentUser());
  });
}
