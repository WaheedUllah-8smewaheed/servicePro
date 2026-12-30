import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/offers/data/datasources/offers_remote_datasource.dart';
import 'package:mobile/features/offers/data/repositories/offers_repository_impl.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/domain/repositories/offers_repository.dart';
import 'package:mobile/features/offers/domain/usecases/accept_offer_usecase.dart';
import 'package:mobile/features/offers/domain/usecases/get_job_offers_usecase.dart';
import 'package:mobile/features/offers/domain/usecases/get_my_offers_usecase.dart';
import 'package:mobile/features/offers/domain/usecases/submit_offer_usecase.dart';
import 'package:mobile/features/offers/domain/usecases/withdraw_offer_usecase.dart';
import 'package:mobile/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'offers_providers.g.dart';

@riverpod
OffersRemoteDataSource offersRemoteDataSource(Ref ref) {
  return OffersRemoteDataSourceImpl(ref.watch(dioProvider));
}

@riverpod
OffersRepository offersRepository(Ref ref) {
  return OffersRepositoryImpl(ref.watch(offersRemoteDataSourceProvider));
}

@riverpod
GetJobOffersUseCase getJobOffersUseCase(Ref ref) {
  return GetJobOffersUseCase(ref.watch(offersRepositoryProvider));
}

@riverpod
SubmitOfferUseCase submitOfferUseCase(Ref ref) {
  return SubmitOfferUseCase(ref.watch(offersRepositoryProvider));
}

@riverpod
AcceptOfferUseCase acceptOfferUseCase(Ref ref) {
  return AcceptOfferUseCase(ref.watch(offersRepositoryProvider));
}

@riverpod
WithdrawOfferUseCase withdrawOfferUseCase(Ref ref) {
  return WithdrawOfferUseCase(ref.watch(offersRepositoryProvider));
}

@riverpod
GetMyOffersUseCase getMyOffersUseCase(Ref ref) {
  return GetMyOffersUseCase(ref.watch(offersRepositoryProvider));
}

@riverpod
Future<List<OfferEntity>> jobOffers(Ref ref, int jobId) async {
  final result = await ref.watch(getJobOffersUseCaseProvider).call(jobId);
  return switch (result) {
    Success(:final data) => data,
    Error(:final failure) => throw failure,
  };
}

class PaginatedMyOffersState {
  const PaginatedMyOffersState({
    required this.offers,
    required this.currentPage,
    required this.hasNext,
    this.isLoadingMore = false,
  });

  final List<MyOfferEntity> offers;
  final int currentPage;
  final bool hasNext;
  final bool isLoadingMore;

  PaginatedMyOffersState copyWith({
    List<MyOfferEntity>? offers,
    int? currentPage,
    bool? hasNext,
    bool? isLoadingMore,
  }) {
    return PaginatedMyOffersState(
      offers: offers ?? this.offers,
      currentPage: currentPage ?? this.currentPage,
      hasNext: hasNext ?? this.hasNext,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

@riverpod
class MyOffersController extends _$MyOffersController {
  @override
  Future<PaginatedMyOffersState> build() async {
    ref.watch(authStateProvider.select((s) => s.userId));
    return _fetchPage(1);
  }

  Future<PaginatedMyOffersState> _fetchPage(int page) async {
    final result = await ref.read(getMyOffersUseCaseProvider).call(page: page);
    return switch (result) {
      Success(:final data) => PaginatedMyOffersState(
          offers: data.results,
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
        await ref.read(getMyOffersUseCaseProvider).call(page: nextPage);

    switch (result) {
      case Success(:final data):
        state = AsyncData(
          current.copyWith(
            offers: [...current.offers, ...data.results],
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

@riverpod
class OfferActionsController extends _$OfferActionsController {
  @override
  FutureOr<void> build() {}

  Future<Result<OfferEntity>> submitOffer({
    required int jobId,
    required double price,
    required String etaText,
    String message = '',
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(submitOfferUseCaseProvider).call(
          jobId: jobId,
          price: price,
          etaText: etaText,
          message: message,
        );
    state = const AsyncData(null);

    if (result.isSuccess) {
      ref.invalidate(walletControllerProvider);
      ref.invalidate(jobOffersProvider(jobId));
      ref.invalidate(jobDetailProvider(jobId));
      ref.invalidate(myOffersControllerProvider);
      ref.invalidate(jobFeedControllerProvider);
    }
    return result;
  }

  Future<Result<void>> acceptOffer({
    required int offerId,
    required int jobId,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(acceptOfferUseCaseProvider).call(offerId);
    state = const AsyncData(null);

    if (result.isSuccess) {
      ref.invalidate(jobOffersProvider(jobId));
      ref.invalidate(jobDetailProvider(jobId));
      ref.invalidate(myJobsControllerProvider);
    }
    return result;
  }

  Future<Result<void>> withdrawOffer({
    required int offerId,
    required int jobId,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(withdrawOfferUseCaseProvider).call(offerId);
    state = const AsyncData(null);

    if (result.isSuccess) {
      ref.invalidate(myOffersControllerProvider);
      ref.invalidate(jobOffersProvider(jobId));
    }
    return result;
  }
}
