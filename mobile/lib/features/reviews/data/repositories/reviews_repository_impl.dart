import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/error_mapper.dart';
import 'package:mobile/features/reviews/data/datasources/reviews_remote_datasource.dart';
import 'package:mobile/features/reviews/domain/entities/review_entity.dart';
import 'package:mobile/features/reviews/domain/repositories/reviews_repository.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  const ReviewsRepositoryImpl(this._remoteDataSource);

  final ReviewsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<ReviewEntity>> submitReview({
    required int jobId,
    required int rating,
    String comment = '',
  }) async {
    try {
      final dto = await _remoteDataSource.submitReview(
        jobId: jobId,
        rating: rating,
        comment: comment,
      );
      return Success(dto.toEntity());
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
