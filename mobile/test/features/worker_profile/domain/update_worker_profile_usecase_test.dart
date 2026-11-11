import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/domain/repositories/worker_profile_repository.dart';
import 'package:mobile/features/worker_profile/domain/usecases/update_worker_profile_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockWorkerProfileRepository extends Mock
    implements WorkerProfileRepository {}

void main() {
  late MockWorkerProfileRepository mockRepo;
  late UpdateWorkerProfileUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const UpdateWorkerProfileParams());
  });

  setUp(() {
    mockRepo = MockWorkerProfileRepository();
    useCase = UpdateWorkerProfileUseCase(mockRepo);
  });

  test('rejects invalid CNIC length and negative experience years', () async {
    final badCnic = await useCase(
      const UpdateWorkerProfileParams(cnicNumber: '12345'),
    );
    expect(badCnic.failureOrNull, isA<ValidationFailure>());

    final badExp = await useCase(
      const UpdateWorkerProfileParams(experienceYears: -2),
    );
    expect(badExp.failureOrNull, isA<ValidationFailure>());

    verifyNever(() => mockRepo.updateMyProfile(any()));
  });

  test('calls repository when CNIC and experience are valid', () async {
    const entity = WorkerProfileEntity(
      id: 1,
      name: 'Tariq',
      phone: '03003333333',
      bio: 'Plumber',
      experienceYears: 5,
      categories: [],
      areas: [],
      cnicNumber: '37405-1234567-1',
      verificationStatus: VerificationStatus.pending,
      rejectionReason: '',
      tier: WorkerTier.newTier,
      ratingAvg: 0.0,
      ratingCount: 0,
      jobsCompleted: 0,
      isAvailable: true,
    );

    when(() => mockRepo.updateMyProfile(any()))
        .thenAnswer((_) async => const Success(entity));

    final result = await useCase(
      const UpdateWorkerProfileParams(
        cnicNumber: '37405-1234567-1',
        experienceYears: 5,
      ),
    );

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull, entity);
  });
}
