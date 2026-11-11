import 'package:equatable/equatable.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';

enum OfferStatus {
  pending('pending'),
  accepted('accepted'),
  rejected('rejected'),
  withdrawn('withdrawn');

  const OfferStatus(this.apiValue);
  final String apiValue;

  static OfferStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'accepted' => OfferStatus.accepted,
      'rejected' => OfferStatus.rejected,
      'withdrawn' => OfferStatus.withdrawn,
      _ => OfferStatus.pending,
    };
  }
}

class OfferEntity extends Equatable {
  const OfferEntity({
    required this.id,
    required this.jobId,
    required this.workerId,
    required this.workerName,
    this.workerPhone,
    this.workerPhotoUrl,
    required this.workerTier,
    required this.workerRatingAvg,
    required this.workerRatingCount,
    required this.workerJobsCompleted,
    required this.price,
    required this.etaText,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final int jobId;
  final int workerId;
  final String workerName;
  final String? workerPhone;
  final String? workerPhotoUrl;
  final String workerTier;
  final double workerRatingAvg;
  final int workerRatingCount;
  final int workerJobsCompleted;
  final double price;
  final String etaText;
  final String message;
  final OfferStatus status;
  final DateTime createdAt;

  bool get isPending => status == OfferStatus.pending;
  bool get isAccepted => status == OfferStatus.accepted;

  @override
  List<Object?> get props => [
        id,
        jobId,
        workerId,
        workerName,
        workerPhone,
        workerPhotoUrl,
        workerTier,
        workerRatingAvg,
        workerRatingCount,
        workerJobsCompleted,
        price,
        etaText,
        message,
        status,
        createdAt,
      ];
}

class MyOfferEntity extends Equatable {
  const MyOfferEntity({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.jobStatus,
    required this.jobCategory,
    required this.jobArea,
    required this.customerName,
    this.customerPhone,
    required this.price,
    required this.etaText,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final int jobId;
  final String jobTitle;
  final JobStatus jobStatus;
  final String jobCategory;
  final String jobArea;
  final String customerName;
  final String? customerPhone;
  final double price;
  final String etaText;
  final String message;
  final OfferStatus status;
  final DateTime createdAt;

  bool get isPending => status == OfferStatus.pending;
  bool get isAccepted => status == OfferStatus.accepted;
  bool get canWithdraw =>
      status == OfferStatus.pending &&
      (jobStatus == JobStatus.posted || jobStatus == JobStatus.offersReceived);

  @override
  List<Object?> get props => [
        id,
        jobId,
        jobTitle,
        jobStatus,
        jobCategory,
        jobArea,
        customerName,
        customerPhone,
        price,
        etaText,
        message,
        status,
        createdAt,
      ];
}

class PaginatedMyOffers extends Equatable {
  const PaginatedMyOffers({
    required this.count,
    required this.hasNext,
    required this.results,
  });

  final int count;
  final bool hasNext;
  final List<MyOfferEntity> results;

  @override
  List<Object?> get props => [count, hasNext, results];
}
