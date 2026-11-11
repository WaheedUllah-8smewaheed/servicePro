import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';
import 'package:mobile/features/jobs/domain/usecases/create_job_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockJobsRepository extends Mock implements JobsRepository {}

void main() {
  late MockJobsRepository mockRepo;
  late CreateJobUseCase useCase;

  setUpAll(() {
    registerFallbackValue(
      const CreateJobParams(
        categoryId: 1,
        areaId: 1,
        title: 't',
        description: 'd',
        addressText: 'a',
      ),
    );
  });

  setUp(() {
    mockRepo = MockJobsRepository();
    useCase = CreateJobUseCase(mockRepo);
  });

  test('rejects empty title or invalid budget range or >5 images', () async {
    final emptyTitle = await useCase(
      const CreateJobParams(
        categoryId: 1,
        areaId: 1,
        title: '   ',
        description: 'Tap broken',
        addressText: 'F-7',
      ),
    );
    expect(emptyTitle.failureOrNull, isA<ValidationFailure>());

    final badBudget = await useCase(
      const CreateJobParams(
        categoryId: 1,
        areaId: 1,
        title: 'Fix tap',
        description: 'Tap broken',
        addressText: 'F-7',
        budgetMin: 3000,
        budgetMax: 1000,
      ),
    );
    expect(badBudget.failureOrNull, isA<ValidationFailure>());

    final tooManyImages = await useCase(
      CreateJobParams(
        categoryId: 1,
        areaId: 1,
        title: 'Fix tap',
        description: 'Tap broken',
        addressText: 'F-7',
        images: List.generate(
          6,
          (i) => JobImageUpload(bytes: const [1, 2], filename: 'img$i.jpg'),
        ),
      ),
    );
    expect(tooManyImages.failureOrNull, isA<ValidationFailure>());
    verifyNever(() => mockRepo.createJob(any()));
  });

  test('calls repository when params are valid', () async {
    final expectedJob = JobEntity(
      id: 1,
      customerName: 'Ali',
      category: const CategoryEntity(
        id: 1,
        name: 'Plumber',
        nameUr: 'پلمبر',
        slug: 'plumber',
        isActive: true,
      ),
      area: const AreaEntity(
        id: 1,
        city: 'Islamabad',
        name: 'F-7',
        isActive: true,
      ),
      title: 'Fix tap',
      description: 'Water tap dripping',
      addressText: 'House 1, F-7',
      preferredTime: 'Today 4 PM',
      status: JobStatus.posted,
      offersCount: 0,
      images: const [],
      createdAt: DateTime(2026, 11, 10),
      updatedAt: DateTime(2026, 11, 10),
    );

    when(() => mockRepo.createJob(any(),
            onSendProgress: any(named: 'onSendProgress')))
        .thenAnswer((_) async => Success(expectedJob));

    final result = await useCase(
      const CreateJobParams(
        categoryId: 1,
        areaId: 1,
        title: 'Fix tap',
        description: 'Water tap dripping',
        addressText: 'House 1, F-7',
      ),
    );

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull, expectedJob);
  });
}
