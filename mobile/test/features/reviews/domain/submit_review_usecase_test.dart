import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/reviews/domain/entities/review_entity.dart';
import 'package:mobile/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:mobile/features/reviews/domain/usecases/submit_review_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockReviewsRepository extends Mock implements ReviewsRepository {}

void main() {
  late MockReviewsRepository mockRepo;
  late SubmitReviewUseCase useCase;

  setUp(() {
    mockRepo = MockReviewsRepository();
    useCase = SubmitReviewUseCase(mockRepo);
  });

  test('rejects ratings outside 1..5 range', () async {
    final low = await useCase(jobId: 1, rating: 0);
    expect(low.failureOrNull, isA<ValidationFailure>());

    final high = await useCase(jobId: 1, rating: 6);
    expect(high.failureOrNull, isA<ValidationFailure>());

    verifyNever(
      () => mockRepo.submitReview(
        jobId: any(named: 'jobId'),
        rating: any(named: 'rating'),
        comment: any(named: 'comment'),
      ),
    );
  });

  test('submits trimmed comment when rating is valid', () async {
    final entity = ReviewEntity(
      id: 1,
      jobId: 10,
      reviewerName: 'Ali',
      workerName: 'Tariq',
      rating: 5,
      comment: 'Great service!',
      createdAt: DateTime(2026, 11, 11),
    );

    when(
      () => mockRepo.submitReview(
        jobId: 10,
        rating: 5,
        comment: 'Great service!',
      ),
    ).thenAnswer((_) async => Success(entity));

    final result = await useCase(
      jobId: 10,
      rating: 5,
      comment: '  Great service!  ',
    );

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull, entity);
  });
}
