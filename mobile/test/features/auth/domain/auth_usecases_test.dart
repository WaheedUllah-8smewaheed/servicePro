import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/auth/domain/entities/auth_session.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:mobile/features/auth/domain/usecases/request_otp_usecase.dart';
import 'package:mobile/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  late RequestOtpUseCase requestOtpUseCase;
  late VerifyOtpUseCase verifyOtpUseCase;
  late CompleteProfileUseCase completeProfileUseCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    requestOtpUseCase = RequestOtpUseCase(mockRepo);
    verifyOtpUseCase = VerifyOtpUseCase(mockRepo);
    completeProfileUseCase = CompleteProfileUseCase(mockRepo);
  });

  group('RequestOtpUseCase', () {
    test('returns ValidationFailure when phone is empty', () async {
      final result = await requestOtpUseCase('   ');
      expect(result, isA<Error<String?>>());
      expect(result.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => mockRepo.requestOtp(any()));
    });

    test('strips whitespace/hyphens and calls repository', () async {
      when(() => mockRepo.requestOtp('03001234567'))
          .thenAnswer((_) async => const Success('123456'));

      final result = await requestOtpUseCase(' 0300-1234567 ');
      expect(result, const Success<String?>('123456'));
      verify(() => mockRepo.requestOtp('03001234567')).called(1);
    });
  });

  group('VerifyOtpUseCase', () {
    test('returns ValidationFailure when code is not 6 digits', () async {
      final result = await verifyOtpUseCase(phone: '03001234567', code: '123');
      expect(result.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => mockRepo.verifyOtp(
          phone: any(named: 'phone'), code: any(named: 'code')));
    });

    test('returns AuthSession on valid OTP', () async {
      final user = UserEntity(
        id: 1,
        phone: '03001234567',
        name: 'Ali',
        role: UserRole.customer,
        isActive: true,
        createdAt: DateTime(2026, 11, 10),
      );
      final session = AuthSession(user: user, isNewUser: false);

      when(() => mockRepo.verifyOtp(phone: '03001234567', code: '123456'))
          .thenAnswer((_) async => Success(session));

      final result =
          await verifyOtpUseCase(phone: '03001234567', code: '123456');
      expect(result.dataOrNull, session);
    });
  });

  group('CompleteProfileUseCase', () {
    test('rejects empty name or admin role', () async {
      final emptyRes =
          await completeProfileUseCase(name: '  ', role: UserRole.customer);
      expect(emptyRes.failureOrNull, isA<ValidationFailure>());

      final adminRes =
          await completeProfileUseCase(name: 'Ali', role: UserRole.admin);
      expect(adminRes.failureOrNull, isA<ValidationFailure>());
    });

    test('calls repository when valid', () async {
      final user = UserEntity(
        id: 2,
        phone: '03009998888',
        name: 'Tariq',
        role: UserRole.worker,
        isActive: true,
        createdAt: DateTime(2026, 11, 10),
      );

      when(() => mockRepo.completeProfile(name: 'Tariq', role: UserRole.worker))
          .thenAnswer((_) async => Success(user));

      final result =
          await completeProfileUseCase(name: 'Tariq', role: UserRole.worker);
      expect(result.dataOrNull, user);
    });
  });
}
