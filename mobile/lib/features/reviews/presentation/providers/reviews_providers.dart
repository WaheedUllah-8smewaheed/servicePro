import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/reviews/data/datasources/reviews_remote_datasource.dart';
import 'package:mobile/features/reviews/data/repositories/reviews_repository_impl.dart';
import 'package:mobile/features/reviews/domain/entities/review_entity.dart';
import 'package:mobile/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:mobile/features/reviews/domain/usecases/submit_review_usecase.dart';
import 'package:mobile/features/worker_profile/presentation/providers/worker_profile_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reviews_providers.g.dart';

@riverpod
ReviewsRemoteDataSource reviewsRemoteDataSource(Ref ref) {
  return ReviewsRemoteDataSourceImpl(ref.watch(dioProvider));
}

@riverpod
ReviewsRepository reviewsRepository(Ref ref) {
  return ReviewsRepositoryImpl(ref.watch(reviewsRemoteDataSourceProvider));
}

@riverpod
SubmitReviewUseCase submitReviewUseCase(Ref ref) {
  return SubmitReviewUseCase(ref.watch(reviewsRepositoryProvider));
}

@riverpod
class ReviewController extends _$ReviewController {
  @override
  FutureOr<void> build() {}

  Future<Result<ReviewEntity>> submitReview({
    required int jobId,
    required int rating,
    String comment = '',
    int? workerId,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(submitReviewUseCaseProvider).call(
          jobId: jobId,
          rating: rating,
          comment: comment,
        );
    state = const AsyncData(null);

    if (result.isSuccess) {
      ref.invalidate(jobDetailProvider(jobId));
      ref.invalidate(myJobsControllerProvider);
      if (workerId != null) {
        ref.invalidate(publicWorkerProfileProvider(workerId));
      }
    }
    return result;
  }
}
