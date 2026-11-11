// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offers_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$offersRemoteDataSourceHash() =>
    r'30b78d39ce56d4e12bd1f4f901687cd4245cdfd4';

/// See also [offersRemoteDataSource].
@ProviderFor(offersRemoteDataSource)
final offersRemoteDataSourceProvider =
    AutoDisposeProvider<OffersRemoteDataSource>.internal(
  offersRemoteDataSource,
  name: r'offersRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$offersRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef OffersRemoteDataSourceRef
    = AutoDisposeProviderRef<OffersRemoteDataSource>;
String _$offersRepositoryHash() => r'f5a66213b0d6863c6b11a9f71d33793fa9928784';

/// See also [offersRepository].
@ProviderFor(offersRepository)
final offersRepositoryProvider = AutoDisposeProvider<OffersRepository>.internal(
  offersRepository,
  name: r'offersRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$offersRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef OffersRepositoryRef = AutoDisposeProviderRef<OffersRepository>;
String _$getJobOffersUseCaseHash() =>
    r'072a794e9a42e3379061c249456bdd9529720f06';

/// See also [getJobOffersUseCase].
@ProviderFor(getJobOffersUseCase)
final getJobOffersUseCaseProvider =
    AutoDisposeProvider<GetJobOffersUseCase>.internal(
  getJobOffersUseCase,
  name: r'getJobOffersUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getJobOffersUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetJobOffersUseCaseRef = AutoDisposeProviderRef<GetJobOffersUseCase>;
String _$submitOfferUseCaseHash() =>
    r'b20639ec57d010d5c36c38edac22d03a5d3e400a';

/// See also [submitOfferUseCase].
@ProviderFor(submitOfferUseCase)
final submitOfferUseCaseProvider =
    AutoDisposeProvider<SubmitOfferUseCase>.internal(
  submitOfferUseCase,
  name: r'submitOfferUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$submitOfferUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SubmitOfferUseCaseRef = AutoDisposeProviderRef<SubmitOfferUseCase>;
String _$acceptOfferUseCaseHash() =>
    r'ee0468b3dd8a6359cbe84f210927bfdb28dcf0ed';

/// See also [acceptOfferUseCase].
@ProviderFor(acceptOfferUseCase)
final acceptOfferUseCaseProvider =
    AutoDisposeProvider<AcceptOfferUseCase>.internal(
  acceptOfferUseCase,
  name: r'acceptOfferUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$acceptOfferUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AcceptOfferUseCaseRef = AutoDisposeProviderRef<AcceptOfferUseCase>;
String _$withdrawOfferUseCaseHash() =>
    r'32b0317d2b11886a8a73a0728334ae865ccf4ca6';

/// See also [withdrawOfferUseCase].
@ProviderFor(withdrawOfferUseCase)
final withdrawOfferUseCaseProvider =
    AutoDisposeProvider<WithdrawOfferUseCase>.internal(
  withdrawOfferUseCase,
  name: r'withdrawOfferUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$withdrawOfferUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WithdrawOfferUseCaseRef = AutoDisposeProviderRef<WithdrawOfferUseCase>;
String _$getMyOffersUseCaseHash() =>
    r'8099723f93d6aef3482b92659ed4f7057eb1905c';

/// See also [getMyOffersUseCase].
@ProviderFor(getMyOffersUseCase)
final getMyOffersUseCaseProvider =
    AutoDisposeProvider<GetMyOffersUseCase>.internal(
  getMyOffersUseCase,
  name: r'getMyOffersUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getMyOffersUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetMyOffersUseCaseRef = AutoDisposeProviderRef<GetMyOffersUseCase>;
String _$jobOffersHash() => r'3d1435475c27d8a78f16b5d6fee726c7977f021e';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [jobOffers].
@ProviderFor(jobOffers)
const jobOffersProvider = JobOffersFamily();

/// See also [jobOffers].
class JobOffersFamily extends Family<AsyncValue<List<OfferEntity>>> {
  /// See also [jobOffers].
  const JobOffersFamily();

  /// See also [jobOffers].
  JobOffersProvider call(
    int jobId,
  ) {
    return JobOffersProvider(
      jobId,
    );
  }

  @override
  JobOffersProvider getProviderOverride(
    covariant JobOffersProvider provider,
  ) {
    return call(
      provider.jobId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'jobOffersProvider';
}

/// See also [jobOffers].
class JobOffersProvider extends AutoDisposeFutureProvider<List<OfferEntity>> {
  /// See also [jobOffers].
  JobOffersProvider(
    int jobId,
  ) : this._internal(
          (ref) => jobOffers(
            ref as JobOffersRef,
            jobId,
          ),
          from: jobOffersProvider,
          name: r'jobOffersProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$jobOffersHash,
          dependencies: JobOffersFamily._dependencies,
          allTransitiveDependencies: JobOffersFamily._allTransitiveDependencies,
          jobId: jobId,
        );

  JobOffersProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.jobId,
  }) : super.internal();

  final int jobId;

  @override
  Override overrideWith(
    FutureOr<List<OfferEntity>> Function(JobOffersRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: JobOffersProvider._internal(
        (ref) => create(ref as JobOffersRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        jobId: jobId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<OfferEntity>> createElement() {
    return _JobOffersProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is JobOffersProvider && other.jobId == jobId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, jobId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin JobOffersRef on AutoDisposeFutureProviderRef<List<OfferEntity>> {
  /// The parameter `jobId` of this provider.
  int get jobId;
}

class _JobOffersProviderElement
    extends AutoDisposeFutureProviderElement<List<OfferEntity>>
    with JobOffersRef {
  _JobOffersProviderElement(super.provider);

  @override
  int get jobId => (origin as JobOffersProvider).jobId;
}

String _$myOffersControllerHash() =>
    r'c200d91cd2595463a69c9f71b44c036352d4282d';

/// See also [MyOffersController].
@ProviderFor(MyOffersController)
final myOffersControllerProvider = AutoDisposeAsyncNotifierProvider<
    MyOffersController, PaginatedMyOffersState>.internal(
  MyOffersController.new,
  name: r'myOffersControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$myOffersControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MyOffersController = AutoDisposeAsyncNotifier<PaginatedMyOffersState>;
String _$offerActionsControllerHash() =>
    r'476134ac65df653ba073a0b54c05939024b0efbe';

/// See also [OfferActionsController].
@ProviderFor(OfferActionsController)
final offerActionsControllerProvider =
    AutoDisposeAsyncNotifierProvider<OfferActionsController, void>.internal(
  OfferActionsController.new,
  name: r'offerActionsControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$offerActionsControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$OfferActionsController = AutoDisposeAsyncNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
