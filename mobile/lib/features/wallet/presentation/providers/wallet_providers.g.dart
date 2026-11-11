// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$walletRemoteDataSourceHash() =>
    r'cd1632375454bc1c552a8a4fe4803fa6cfe5448d';

/// See also [walletRemoteDataSource].
@ProviderFor(walletRemoteDataSource)
final walletRemoteDataSourceProvider =
    AutoDisposeProvider<WalletRemoteDataSource>.internal(
  walletRemoteDataSource,
  name: r'walletRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$walletRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WalletRemoteDataSourceRef
    = AutoDisposeProviderRef<WalletRemoteDataSource>;
String _$walletRepositoryHash() => r'7360ae011ebd82fe00eab31a19f7340ee49bc893';

/// See also [walletRepository].
@ProviderFor(walletRepository)
final walletRepositoryProvider = AutoDisposeProvider<WalletRepository>.internal(
  walletRepository,
  name: r'walletRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$walletRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WalletRepositoryRef = AutoDisposeProviderRef<WalletRepository>;
String _$getWalletUseCaseHash() => r'9123a50592c12c228f718f15d871663f3844019b';

/// See also [getWalletUseCase].
@ProviderFor(getWalletUseCase)
final getWalletUseCaseProvider = AutoDisposeProvider<GetWalletUseCase>.internal(
  getWalletUseCase,
  name: r'getWalletUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getWalletUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetWalletUseCaseRef = AutoDisposeProviderRef<GetWalletUseCase>;
String _$walletControllerHash() => r'4d473fd6fd7d798f55406079521847dfb924c2de';

/// See also [WalletController].
@ProviderFor(WalletController)
final walletControllerProvider =
    AutoDisposeAsyncNotifierProvider<WalletController, WalletEntity>.internal(
  WalletController.new,
  name: r'walletControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$walletControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$WalletController = AutoDisposeAsyncNotifier<WalletEntity>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
