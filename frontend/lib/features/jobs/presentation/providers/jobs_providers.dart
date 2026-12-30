import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/utils/image_compressor.dart';
import 'package:mobile/features/jobs/data/datasources/jobs_remote_datasource.dart';
import 'package:mobile/features/jobs/data/repositories/jobs_repository_impl.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/domain/repositories/jobs_repository.dart';
import 'package:mobile/features/jobs/domain/usecases/cancel_job_usecase.dart';
import 'package:mobile/features/jobs/domain/usecases/complete_job_usecase.dart';
import 'package:mobile/features/jobs/domain/usecases/create_job_usecase.dart';
import 'package:mobile/features/jobs/domain/usecases/get_job_detail_usecase.dart';
import 'package:mobile/features/jobs/domain/usecases/get_job_feed_usecase.dart';
import 'package:mobile/features/jobs/domain/usecases/get_my_jobs_usecase.dart';
import 'package:mobile/features/jobs/domain/usecases/start_job_usecase.dart';
import 'package:mobile/features/offers/presentation/providers/offers_providers.dart';
import 'package:mobile/features/payments/presentation/providers/payments_providers.dart';
import 'package:mobile/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:mobile/features/worker_profile/presentation/providers/worker_profile_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'jobs_providers.g.dart';

@riverpod
JobsRemoteDataSource jobsRemoteDataSource(Ref ref) {
  return JobsRemoteDataSourceImpl(ref.watch(dioProvider));
}

@riverpod
JobsRepository jobsRepository(Ref ref) {
  return JobsRepositoryImpl(ref.watch(jobsRemoteDataSourceProvider));
}

@riverpod
CreateJobUseCase createJobUseCase(Ref ref) {
  return CreateJobUseCase(ref.watch(jobsRepositoryProvider));
}

@riverpod
GetMyJobsUseCase getMyJobsUseCase(Ref ref) {
  return GetMyJobsUseCase(ref.watch(jobsRepositoryProvider));
}

@riverpod
GetJobFeedUseCase getJobFeedUseCase(Ref ref) {
  return GetJobFeedUseCase(ref.watch(jobsRepositoryProvider));
}

@riverpod
GetJobDetailUseCase getJobDetailUseCase(Ref ref) {
  return GetJobDetailUseCase(ref.watch(jobsRepositoryProvider));
}

@riverpod
CancelJobUseCase cancelJobUseCase(Ref ref) {
  return CancelJobUseCase(ref.watch(jobsRepositoryProvider));
}

@riverpod
StartJobUseCase startJobUseCase(Ref ref) {
  return StartJobUseCase(ref.watch(jobsRepositoryProvider));
}

@riverpod
CompleteJobUseCase completeJobUseCase(Ref ref) {
  return CompleteJobUseCase(ref.watch(jobsRepositoryProvider));
}

class PaginatedJobsState {
  const PaginatedJobsState({
    required this.jobs,
    required this.currentPage,
    required this.hasNext,
    this.isLoadingMore = false,
  });

  final List<JobEntity> jobs;
  final int currentPage;
  final bool hasNext;
  final bool isLoadingMore;

  PaginatedJobsState copyWith({
    List<JobEntity>? jobs,
    int? currentPage,
    bool? hasNext,
    bool? isLoadingMore,
  }) {
    return PaginatedJobsState(
      jobs: jobs ?? this.jobs,
      currentPage: currentPage ?? this.currentPage,
      hasNext: hasNext ?? this.hasNext,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

@riverpod
class MyJobsController extends _$MyJobsController {
  @override
  Future<PaginatedJobsState> build() async {
    ref.watch(authStateProvider.select((s) => s.userId));
    return _fetchPage(1);
  }

  Future<PaginatedJobsState> _fetchPage(int page) async {
    final result = await ref.read(getMyJobsUseCaseProvider).call(page: page);
    return switch (result) {
      Success(:final data) => PaginatedJobsState(
          jobs: data.results,
          currentPage: page,
          hasNext: data.hasNext,
        ),
      Error(:final failure) => throw failure,
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPage(1));
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasNext || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));
    final nextPage = current.currentPage + 1;
    final result =
        await ref.read(getMyJobsUseCaseProvider).call(page: nextPage);

    switch (result) {
      case Success(:final data):
        state = AsyncData(
          current.copyWith(
            jobs: [...current.jobs, ...data.results],
            currentPage: nextPage,
            hasNext: data.hasNext,
            isLoadingMore: false,
          ),
        );
      case Error():
        state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }
}

class CreateJobSubmissionState {
  const CreateJobSubmissionState({
    this.isSubmitting = false,
    this.progress = 0.0,
  });

  final bool isSubmitting;
  final double progress;
}

@riverpod
class CreateJobController extends _$CreateJobController {
  @override
  CreateJobSubmissionState build() => const CreateJobSubmissionState();

  Future<Result<JobEntity>> submit({
    required int categoryId,
    required int areaId,
    required String title,
    required String description,
    required String addressText,
    String preferredTime = '',
    double? budgetMin,
    double? budgetMax,
    List<XFile> pickedImages = const [],
  }) async {
    state = const CreateJobSubmissionState(isSubmitting: true, progress: 0.0);

    final compressedImages = <JobImageUpload>[];
    for (final file in pickedImages) {
      final compressed = await ImageCompressor.compress(file);
      compressedImages.add(
        JobImageUpload(
          bytes: compressed.bytes,
          filename: compressed.filename,
        ),
      );
    }

    final result = await ref.read(createJobUseCaseProvider).call(
      CreateJobParams(
        categoryId: categoryId,
        areaId: areaId,
        title: title,
        description: description,
        addressText: addressText,
        preferredTime: preferredTime,
        budgetMin: budgetMin,
        budgetMax: budgetMax,
        images: compressedImages,
      ),
      onSendProgress: (sent, total) {
        if (total > 0) {
          state = CreateJobSubmissionState(
            isSubmitting: true,
            progress: (sent / total).clamp(0.0, 1.0),
          );
        }
      },
    );

    state = const CreateJobSubmissionState(isSubmitting: false, progress: 0.0);

    if (result.isSuccess) {
      ref.invalidate(myJobsControllerProvider);
    }

    return result;
  }
}

@riverpod
Future<JobEntity> jobDetail(Ref ref, int jobId) async {
  final result = await ref.watch(getJobDetailUseCaseProvider).call(jobId);
  return switch (result) {
    Success(:final data) => data,
    Error(:final failure) => throw failure,
  };
}

@riverpod
class JobActionsController extends _$JobActionsController {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> cancelJob(int jobId) async {
    state = const AsyncLoading();
    final result = await ref.read(cancelJobUseCaseProvider).call(jobId);
    state = const AsyncData(null);
    if (result.isSuccess) {
      ref.invalidate(jobDetailProvider(jobId));
      ref.invalidate(myJobsControllerProvider);
    }
    return result;
  }

  Future<Result<void>> startJob(int jobId) async {
    state = const AsyncLoading();
    final result = await ref.read(startJobUseCaseProvider).call(jobId);
    state = const AsyncData(null);
    if (result.isSuccess) {
      ref.invalidate(jobDetailProvider(jobId));
      ref.invalidate(myOffersControllerProvider);
    }
    return result;
  }

  Future<Result<void>> completeJob(int jobId) async {
    state = const AsyncLoading();
    final result = await ref.read(completeJobUseCaseProvider).call(jobId);
    state = const AsyncData(null);
    if (result.isSuccess) {
      ref.invalidate(jobDetailProvider(jobId));
      ref.invalidate(myJobsControllerProvider);
      ref.invalidate(jobPaymentProvider(jobId));
      ref.invalidate(walletControllerProvider);
      ref.invalidate(myWorkerProfileControllerProvider);
    }
    return result;
  }
}

@riverpod
class JobFeedController extends _$JobFeedController {
  @override
  Future<PaginatedJobsState> build() async {
    ref.watch(authStateProvider.select((s) => s.userId));
    return _fetchPage(1);
  }

  Future<PaginatedJobsState> _fetchPage(int page) async {
    final result = await ref.read(getJobFeedUseCaseProvider).call(page: page);
    return switch (result) {
      Success(:final data) => PaginatedJobsState(
          jobs: data.results,
          currentPage: page,
          hasNext: data.hasNext,
        ),
      Error(:final failure) => throw failure,
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPage(1));
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasNext || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));
    final nextPage = current.currentPage + 1;
    final result =
        await ref.read(getJobFeedUseCaseProvider).call(page: nextPage);

    switch (result) {
      case Success(:final data):
        state = AsyncData(
          current.copyWith(
            jobs: [...current.jobs, ...data.results],
            currentPage: nextPage,
            hasNext: data.hasNext,
            isLoadingMore: false,
          ),
        );
      case Error():
        state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }
}
