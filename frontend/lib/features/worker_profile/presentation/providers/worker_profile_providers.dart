import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/utils/image_compressor.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/worker_profile/data/datasources/worker_profile_remote_datasource.dart';
import 'package:mobile/features/worker_profile/data/repositories/worker_profile_repository_impl.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/domain/repositories/worker_profile_repository.dart';
import 'package:mobile/features/worker_profile/domain/usecases/get_my_worker_profile_usecase.dart';
import 'package:mobile/features/worker_profile/domain/usecases/get_public_worker_profile_usecase.dart';
import 'package:mobile/features/worker_profile/domain/usecases/update_worker_profile_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'worker_profile_providers.g.dart';

@riverpod
WorkerProfileRemoteDataSource workerProfileRemoteDataSource(Ref ref) {
  return WorkerProfileRemoteDataSourceImpl(ref.watch(dioProvider));
}

@riverpod
WorkerProfileRepository workerProfileRepository(Ref ref) {
  return WorkerProfileRepositoryImpl(
    ref.watch(workerProfileRemoteDataSourceProvider),
  );
}

@riverpod
GetMyWorkerProfileUseCase getMyWorkerProfileUseCase(Ref ref) {
  return GetMyWorkerProfileUseCase(ref.watch(workerProfileRepositoryProvider));
}

@riverpod
UpdateWorkerProfileUseCase updateWorkerProfileUseCase(Ref ref) {
  return UpdateWorkerProfileUseCase(ref.watch(workerProfileRepositoryProvider));
}

@riverpod
GetPublicWorkerProfileUseCase getPublicWorkerProfileUseCase(Ref ref) {
  return GetPublicWorkerProfileUseCase(
    ref.watch(workerProfileRepositoryProvider),
  );
}

@riverpod
class MyWorkerProfileController extends _$MyWorkerProfileController {
  @override
  Future<WorkerProfileEntity> build() async {
    ref.watch(authStateProvider.select((s) => s.userId));
    return _fetch();
  }

  Future<WorkerProfileEntity> _fetch() async {
    final result = await ref.read(getMyWorkerProfileUseCaseProvider).call();
    return switch (result) {
      Success(:final data) => data,
      Error(:final failure) => throw failure,
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<Result<WorkerProfileEntity>> updateProfile({
    String? bio,
    int? experienceYears,
    List<int>? categoryIds,
    List<int>? areaIds,
    String? cnicNumber,
    bool? isAvailable,
    XFile? profilePhoto,
    XFile? cnicFront,
    XFile? cnicBack,
    XFile? businessPhoto,
  }) async {
    ProfileImageUpload? profileUpload;
    ProfileImageUpload? cnicFrontUpload;
    ProfileImageUpload? cnicBackUpload;
    ProfileImageUpload? businessUpload;

    if (profilePhoto != null) {
      final c = await ImageCompressor.compress(profilePhoto);
      profileUpload = ProfileImageUpload(bytes: c.bytes, filename: c.filename);
    }
    if (cnicFront != null) {
      final c = await ImageCompressor.compress(cnicFront);
      cnicFrontUpload = ProfileImageUpload(bytes: c.bytes, filename: c.filename);
    }
    if (cnicBack != null) {
      final c = await ImageCompressor.compress(cnicBack);
      cnicBackUpload = ProfileImageUpload(bytes: c.bytes, filename: c.filename);
    }
    if (businessPhoto != null) {
      final c = await ImageCompressor.compress(businessPhoto);
      businessUpload =
          ProfileImageUpload(bytes: c.bytes, filename: c.filename);
    }

    final result = await ref.read(updateWorkerProfileUseCaseProvider).call(
          UpdateWorkerProfileParams(
            bio: bio,
            experienceYears: experienceYears,
            categoryIds: categoryIds,
            areaIds: areaIds,
            cnicNumber: cnicNumber,
            isAvailable: isAvailable,
            profilePhoto: profileUpload,
            cnicFront: cnicFrontUpload,
            cnicBack: cnicBackUpload,
            businessPhoto: businessUpload,
          ),
        );

    if (result case Success(:final data)) {
      state = AsyncData(data);
      ref.invalidate(jobFeedControllerProvider);
    }
    return result;
  }
}

@riverpod
Future<WorkerPublicProfileEntity> publicWorkerProfile(
  Ref ref,
  int workerId,
) async {
  final result =
      await ref.watch(getPublicWorkerProfileUseCaseProvider).call(workerId);
  return switch (result) {
    Success(:final data) => data,
    Error(:final failure) => throw failure,
  };
}
