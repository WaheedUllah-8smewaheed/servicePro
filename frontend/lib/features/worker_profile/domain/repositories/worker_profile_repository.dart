import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';

class ProfileImageUpload {
  const ProfileImageUpload({
    required this.bytes,
    required this.filename,
  });

  final List<int> bytes;
  final String filename;
}

class UpdateWorkerProfileParams {
  const UpdateWorkerProfileParams({
    this.bio,
    this.experienceYears,
    this.categoryIds,
    this.areaIds,
    this.cnicNumber,
    this.isAvailable,
    this.profilePhoto,
    this.cnicFront,
    this.cnicBack,
    this.businessPhoto,
  });

  final String? bio;
  final int? experienceYears;
  final List<int>? categoryIds;
  final List<int>? areaIds;
  final String? cnicNumber;
  final bool? isAvailable;
  final ProfileImageUpload? profilePhoto;
  final ProfileImageUpload? cnicFront;
  final ProfileImageUpload? cnicBack;
  final ProfileImageUpload? businessPhoto;
}

abstract interface class WorkerProfileRepository {
  Future<Result<WorkerProfileEntity>> getMyProfile();

  Future<Result<WorkerProfileEntity>> updateMyProfile(
    UpdateWorkerProfileParams params,
  );

  Future<Result<WorkerPublicProfileEntity>> getPublicProfile(int workerId);
}
