import 'package:equatable/equatable.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';

enum VerificationStatus {
  pending('pending'),
  verified('verified'),
  rejected('rejected');

  const VerificationStatus(this.apiValue);
  final String apiValue;

  static VerificationStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'verified' => VerificationStatus.verified,
      'rejected' => VerificationStatus.rejected,
      _ => VerificationStatus.pending,
    };
  }
}

enum WorkerTier {
  newTier('new'),
  verified('verified'),
  topRated('top_rated'),
  pro('pro');

  const WorkerTier(this.apiValue);
  final String apiValue;

  static WorkerTier fromString(String value) {
    return switch (value.toLowerCase()) {
      'verified' => WorkerTier.verified,
      'top_rated' => WorkerTier.topRated,
      'pro' => WorkerTier.pro,
      _ => WorkerTier.newTier,
    };
  }
}

class WorkerProfileEntity extends Equatable {
  const WorkerProfileEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.bio,
    required this.experienceYears,
    this.profilePhotoUrl,
    required this.categories,
    required this.areas,
    required this.cnicNumber,
    this.cnicFrontUrl,
    this.cnicBackUrl,
    this.businessPhotoUrl,
    required this.verificationStatus,
    required this.rejectionReason,
    required this.tier,
    required this.ratingAvg,
    required this.ratingCount,
    required this.jobsCompleted,
    required this.isAvailable,
  });

  final int id;
  final String name;
  final String phone;
  final String bio;
  final int experienceYears;
  final String? profilePhotoUrl;
  final List<CategoryEntity> categories;
  final List<AreaEntity> areas;
  final String cnicNumber;
  final String? cnicFrontUrl;
  final String? cnicBackUrl;
  final String? businessPhotoUrl;
  final VerificationStatus verificationStatus;
  final String rejectionReason;
  final WorkerTier tier;
  final double ratingAvg;
  final int ratingCount;
  final int jobsCompleted;
  final bool isAvailable;

  bool get isVerified => verificationStatus == VerificationStatus.verified;
  bool get isPending => verificationStatus == VerificationStatus.pending;
  bool get isRejected => verificationStatus == VerificationStatus.rejected;
  bool get hasVerificationDocuments =>
      cnicNumber.trim().isNotEmpty &&
      cnicFrontUrl != null &&
      cnicBackUrl != null &&
      businessPhotoUrl != null;

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        bio,
        experienceYears,
        profilePhotoUrl,
        categories,
        areas,
        cnicNumber,
        cnicFrontUrl,
        cnicBackUrl,
        businessPhotoUrl,
        verificationStatus,
        rejectionReason,
        tier,
        ratingAvg,
        ratingCount,
        jobsCompleted,
        isAvailable,
      ];
}

class WorkerPublicProfileEntity extends Equatable {
  const WorkerPublicProfileEntity({
    required this.id,
    required this.workerId,
    required this.name,
    this.profilePhotoUrl,
    this.businessPhotoUrl,
    required this.bio,
    required this.experienceYears,
    required this.tier,
    required this.ratingAvg,
    required this.ratingCount,
    required this.jobsCompleted,
    required this.isAvailable,
    required this.isVerified,
    required this.categories,
    required this.areas,
  });

  final int id;
  final int workerId;
  final String name;
  final String? profilePhotoUrl;
  final String? businessPhotoUrl;
  final String bio;
  final int experienceYears;
  final WorkerTier tier;
  final double ratingAvg;
  final int ratingCount;
  final int jobsCompleted;
  final bool isAvailable;
  final bool isVerified;
  final List<CategoryEntity> categories;
  final List<AreaEntity> areas;

  @override
  List<Object?> get props => [
        id,
        workerId,
        name,
        profilePhotoUrl,
        businessPhotoUrl,
        bio,
        experienceYears,
        tier,
        ratingAvg,
        ratingCount,
        jobsCompleted,
        isAvailable,
        isVerified,
        categories,
        areas,
      ];
}
