import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/reviews/domain/entities/review_entity.dart';

part 'review_dto.freezed.dart';
part 'review_dto.g.dart';

@freezed
class ReviewDto with _$ReviewDto {
  const factory ReviewDto({
    required int id,
    @JsonKey(name: 'job_id') required int jobId,
    @JsonKey(name: 'reviewer_name') @Default('') String reviewerName,
    @JsonKey(name: 'worker_name') @Default('') String workerName,
    required int rating,
    @Default('') String comment,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _ReviewDto;

  const ReviewDto._();

  factory ReviewDto.fromJson(Map<String, dynamic> json) =>
      _$ReviewDtoFromJson(json);

  ReviewEntity toEntity() {
    return ReviewEntity(
      id: id,
      jobId: jobId,
      reviewerName: reviewerName,
      workerName: workerName,
      rating: rating,
      comment: comment,
      createdAt: createdAt,
    );
  }
}
