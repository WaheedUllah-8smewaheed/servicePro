import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/reviews/data/models/review_dto.dart';

abstract interface class ReviewsRemoteDataSource {
  Future<ReviewDto> submitReview({
    required int jobId,
    required int rating,
    String comment = '',
  });
}

class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  const ReviewsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ReviewDto> submitReview({
    required int jobId,
    required int rating,
    String comment = '',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.jobReview(jobId),
      data: {
        'rating': rating,
        'comment': comment,
      },
    );
    final reviewJson = response.data!['review'] as Map<String, dynamic>;
    return ReviewDto.fromJson(reviewJson);
  }
}
