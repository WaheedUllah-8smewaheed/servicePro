import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/reviews/domain/entities/review_entity.dart';

abstract interface class ReviewsRepository {
  Future<Result<ReviewEntity>> submitReview({
    required int jobId,
    required int rating,
    String comment = '',
  });
}
