import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:mobile/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';
import 'package:mobile/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:mobile/features/wallet/domain/usecases/get_wallet_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'wallet_providers.g.dart';

final walletTopUpAccountsProvider =
    FutureProvider<List<WalletTopUpAccountEntity>>((ref) async {
  final result = await ref.watch(walletRepositoryProvider).getTopUpAccounts();
  return switch (result) {
    Success(:final data) => data,
    Error(:final failure) => throw failure,
  };
});

final walletTopUpRequestsProvider =
    FutureProvider<List<WalletTopUpRequestEntity>>((ref) async {
  final result = await ref.watch(walletRepositoryProvider).getTopUpRequests();
  return switch (result) {
    Success(:final data) => data,
    Error(:final failure) => throw failure,
  };
});

@riverpod
WalletRemoteDataSource walletRemoteDataSource(Ref ref) {
  return WalletRemoteDataSourceImpl(ref.watch(dioProvider));
}

@riverpod
WalletRepository walletRepository(Ref ref) {
  return WalletRepositoryImpl(ref.watch(walletRemoteDataSourceProvider));
}

@riverpod
GetWalletUseCase getWalletUseCase(Ref ref) {
  return GetWalletUseCase(ref.watch(walletRepositoryProvider));
}

@riverpod
class WalletController extends _$WalletController {
  @override
  Future<WalletEntity> build() async {
    ref.watch(authStateProvider.select((s) => s.userId));
    return _fetch();
  }

  Future<WalletEntity> _fetch() async {
    final result = await ref.read(getWalletUseCaseProvider).call();
    return switch (result) {
      Success(:final data) => data,
      Error(:final failure) => throw failure,
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}
