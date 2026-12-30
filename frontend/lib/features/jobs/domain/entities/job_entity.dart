import 'package:equatable/equatable.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/jobs/domain/entities/accepted_worker_entity.dart';
import 'package:mobile/features/jobs/domain/entities/job_image_entity.dart';

enum JobStatus {
  posted('posted'),
  offersReceived('offers_received'),
  accepted('accepted'),
  inProgress('in_progress'),
  completed('completed'),
  cancelled('cancelled'),
  disputed('disputed');

  const JobStatus(this.apiValue);
  final String apiValue;

  static JobStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'offers_received' => JobStatus.offersReceived,
      'accepted' => JobStatus.accepted,
      'in_progress' => JobStatus.inProgress,
      'completed' => JobStatus.completed,
      'cancelled' => JobStatus.cancelled,
      'disputed' => JobStatus.disputed,
      _ => JobStatus.posted,
    };
  }
}

class JobReviewSummaryEntity extends Equatable {
  const JobReviewSummaryEntity({
    required this.id,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final int id;
  final int rating;
  final String comment;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, rating, comment, createdAt];
}

class JobEntity extends Equatable {
  const JobEntity({
    required this.id,
    required this.customerName,
    this.customerPhone,
    required this.category,
    required this.area,
    required this.title,
    required this.description,
    required this.addressText,
    required this.preferredTime,
    this.budgetMin,
    this.budgetMax,
    required this.status,
    required this.offersCount,
    this.acceptedOfferId,
    this.acceptedWorker,
    this.review,
    required this.images,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  final int id;
  final String customerName;
  final String? customerPhone;
  final CategoryEntity category;
  final AreaEntity area;
  final String title;
  final String description;
  final String addressText;
  final String preferredTime;
  final double? budgetMin;
  final double? budgetMax;
  final JobStatus status;
  final int offersCount;
  final int? acceptedOfferId;
  final AcceptedWorkerEntity? acceptedWorker;
  final JobReviewSummaryEntity? review;
  final List<JobImageEntity> images;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  bool get isActive =>
      status == JobStatus.posted ||
      status == JobStatus.offersReceived ||
      status == JobStatus.accepted ||
      status == JobStatus.inProgress ||
      status == JobStatus.disputed;

  bool get isCompleted => status == JobStatus.completed;
  bool get isCancelled => status == JobStatus.cancelled;

  bool get canBeCancelled =>
      status == JobStatus.posted ||
      status == JobStatus.offersReceived ||
      status == JobStatus.accepted;

  bool get isOpenForOffers =>
      status == JobStatus.posted || status == JobStatus.offersReceived;

  @override
  List<Object?> get props => [
        id,
        customerName,
        customerPhone,
        category,
        area,
        title,
        description,
        addressText,
        preferredTime,
        budgetMin,
        budgetMax,
        status,
        offersCount,
        acceptedOfferId,
        acceptedWorker,
        review,
        images,
        createdAt,
        updatedAt,
        completedAt,
      ];
}
