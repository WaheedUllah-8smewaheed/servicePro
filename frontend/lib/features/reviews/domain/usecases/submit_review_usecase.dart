import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/reviews/domain/entities/review_entity.dart';
import 'package:mobile/features/reviews/domain/repositories/reviews_repository.dart';

class SubmitReviewUseCase {
  const SubmitReviewUseCase(this._repository);

  final ReviewsRepository _repository;

  Future<Result<ReviewEntity>> call({
    required int jobId,
    required int rating,
    String comment = '',
  }) async {
    if (rating < 1 || rating > 5) {
      return const Error(
        ValidationFailure('Rating must be between 1 and 5 stars.'),
      );
    }
    return _repository.submitReview(
      jobId: jobId,
      rating: rating,
      comment: comment.trim(),
    );
  }
}
