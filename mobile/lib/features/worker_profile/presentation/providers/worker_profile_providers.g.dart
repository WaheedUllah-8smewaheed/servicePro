// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_profile_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$workerProfileRemoteDataSourceHash() =>
    r'df12ba5981deae4961a5a489570c4940dde69b38';

/// See also [workerProfileRemoteDataSource].
@ProviderFor(workerProfileRemoteDataSource)
final workerProfileRemoteDataSourceProvider =
    AutoDisposeProvider<WorkerProfileRemoteDataSource>.internal(
  workerProfileRemoteDataSource,
  name: r'workerProfileRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$workerProfileRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WorkerProfileRemoteDataSourceRef
    = AutoDisposeProviderRef<WorkerProfileRemoteDataSource>;
String _$workerProfileRepositoryHash() =>
    r'a6e9c0a9b7a0a56f3ca6c9e978b72a4fd1c867e8';

/// See also [workerProfileRepository].
@ProviderFor(workerProfileRepository)
final workerProfileRepositoryProvider =
    AutoDisposeProvider<WorkerProfileRepository>.internal(
  workerProfileRepository,
  name: r'workerProfileRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$workerProfileRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WorkerProfileRepositoryRef
    = AutoDisposeProviderRef<WorkerProfileRepository>;
String _$getMyWorkerProfileUseCaseHash() =>
    r'956fec0e5ab27b46712b1bd2cf07dd1305177b54';

/// See also [getMyWorkerProfileUseCase].
@ProviderFor(getMyWorkerProfileUseCase)
final getMyWorkerProfileUseCaseProvider =
    AutoDisposeProvider<GetMyWorkerProfileUseCase>.internal(
  getMyWorkerProfileUseCase,
  name: r'getMyWorkerProfileUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getMyWorkerProfileUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetMyWorkerProfileUseCaseRef
    = AutoDisposeProviderRef<GetMyWorkerProfileUseCase>;
String _$updateWorkerProfileUseCaseHash() =>
    r'65d39efc836d2dc8965d256dbe2401f5f4144a85';

/// See also [updateWorkerProfileUseCase].
@ProviderFor(updateWorkerProfileUseCase)
final updateWorkerProfileUseCaseProvider =
    AutoDisposeProvider<UpdateWorkerProfileUseCase>.internal(
  updateWorkerProfileUseCase,
  name: r'updateWorkerProfileUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$updateWorkerProfileUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UpdateWorkerProfileUseCaseRef
    = AutoDisposeProviderRef<UpdateWorkerProfileUseCase>;
String _$getPublicWorkerProfileUseCaseHash() =>
    r'b7be7a3315b017da2b1f786253c0ab625167d32e';

/// See also [getPublicWorkerProfileUseCase].
@ProviderFor(getPublicWorkerProfileUseCase)
final getPublicWorkerProfileUseCaseProvider =
    AutoDisposeProvider<GetPublicWorkerProfileUseCase>.internal(
  getPublicWorkerProfileUseCase,
  name: r'getPublicWorkerProfileUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getPublicWorkerProfileUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetPublicWorkerProfileUseCaseRef
    = AutoDisposeProviderRef<GetPublicWorkerProfileUseCase>;
String _$publicWorkerProfileHash() =>
    r'535891a8fd33e051a907857ea54b6963b39d3b0f';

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

/// See also [publicWorkerProfile].
@ProviderFor(publicWorkerProfile)
const publicWorkerProfileProvider = PublicWorkerProfileFamily();

/// See also [publicWorkerProfile].
class PublicWorkerProfileFamily
    extends Family<AsyncValue<WorkerPublicProfileEntity>> {
  /// See also [publicWorkerProfile].
  const PublicWorkerProfileFamily();

  /// See also [publicWorkerProfile].
  PublicWorkerProfileProvider call(
    int workerId,
  ) {
    return PublicWorkerProfileProvider(
      workerId,
    );
  }

  @override
  PublicWorkerProfileProvider getProviderOverride(
    covariant PublicWorkerProfileProvider provider,
  ) {
    return call(
      provider.workerId,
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
  String? get name => r'publicWorkerProfileProvider';
}

/// See also [publicWorkerProfile].
class PublicWorkerProfileProvider
    extends AutoDisposeFutureProvider<WorkerPublicProfileEntity> {
  /// See also [publicWorkerProfile].
  PublicWorkerProfileProvider(
    int workerId,
  ) : this._internal(
          (ref) => publicWorkerProfile(
            ref as PublicWorkerProfileRef,
            workerId,
          ),
          from: publicWorkerProfileProvider,
          name: r'publicWorkerProfileProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$publicWorkerProfileHash,
          dependencies: PublicWorkerProfileFamily._dependencies,
          allTransitiveDependencies:
              PublicWorkerProfileFamily._allTransitiveDependencies,
          workerId: workerId,
        );

  PublicWorkerProfileProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.workerId,
  }) : super.internal();

  final int workerId;

  @override
  Override overrideWith(
    FutureOr<WorkerPublicProfileEntity> Function(
            PublicWorkerProfileRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: PublicWorkerProfileProvider._internal(
        (ref) => create(ref as PublicWorkerProfileRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        workerId: workerId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<WorkerPublicProfileEntity> createElement() {
    return _PublicWorkerProfileProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PublicWorkerProfileProvider && other.workerId == workerId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, workerId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin PublicWorkerProfileRef
    on AutoDisposeFutureProviderRef<WorkerPublicProfileEntity> {
  /// The parameter `workerId` of this provider.
  int get workerId;
}

class _PublicWorkerProfileProviderElement
    extends AutoDisposeFutureProviderElement<WorkerPublicProfileEntity>
    with PublicWorkerProfileRef {
  _PublicWorkerProfileProviderElement(super.provider);

  @override
  int get workerId => (origin as PublicWorkerProfileProvider).workerId;
}

String _$myWorkerProfileControllerHash() =>
    r'2a7610cb9ab3448b1d388167190c7b03421561b9';

/// See also [MyWorkerProfileController].
@ProviderFor(MyWorkerProfileController)
final myWorkerProfileControllerProvider = AutoDisposeAsyncNotifierProvider<
    MyWorkerProfileController, WorkerProfileEntity>.internal(
  MyWorkerProfileController.new,
  name: r'myWorkerProfileControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$myWorkerProfileControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MyWorkerProfileController
    = AutoDisposeAsyncNotifier<WorkerProfileEntity>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
