import 'package:equatable/equatable.dart';

class ReviewEntity extends Equatable {
  const ReviewEntity({
    required this.id,
    required this.jobId,
    required this.reviewerName,
    required this.workerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final int id;
  final int jobId;
  final String reviewerName;
  final String workerName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        jobId,
        reviewerName,
        workerName,
        rating,
        comment,
        createdAt,
      ];
}
