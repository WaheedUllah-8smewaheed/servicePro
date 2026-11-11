// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$catalogRemoteDataSourceHash() =>
    r'14cebfb590e4675a9164e0cc2e2a6a4bdeaeca62';

/// See also [catalogRemoteDataSource].
@ProviderFor(catalogRemoteDataSource)
final catalogRemoteDataSourceProvider =
    Provider<CatalogRemoteDataSource>.internal(
  catalogRemoteDataSource,
  name: r'catalogRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$catalogRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CatalogRemoteDataSourceRef = ProviderRef<CatalogRemoteDataSource>;
String _$catalogRepositoryHash() => r'287af8320f4b77b8533558ebcb3be2d88d4572e2';

/// See also [catalogRepository].
@ProviderFor(catalogRepository)
final catalogRepositoryProvider = Provider<CatalogRepository>.internal(
  catalogRepository,
  name: r'catalogRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$catalogRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CatalogRepositoryRef = ProviderRef<CatalogRepository>;
String _$getCategoriesUseCaseHash() =>
    r'dc61a0f3427a7e05eaec306a2d992750fa64ca16';

/// See also [getCategoriesUseCase].
@ProviderFor(getCategoriesUseCase)
final getCategoriesUseCaseProvider =
    AutoDisposeProvider<GetCategoriesUseCase>.internal(
  getCategoriesUseCase,
  name: r'getCategoriesUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getCategoriesUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetCategoriesUseCaseRef = AutoDisposeProviderRef<GetCategoriesUseCase>;
String _$getAreasUseCaseHash() => r'78f1eaa3bf0dd9b1f0d9b87e4258ba9a4afa7604';

/// See also [getAreasUseCase].
@ProviderFor(getAreasUseCase)
final getAreasUseCaseProvider = AutoDisposeProvider<GetAreasUseCase>.internal(
  getAreasUseCase,
  name: r'getAreasUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$getAreasUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GetAreasUseCaseRef = AutoDisposeProviderRef<GetAreasUseCase>;
String _$categoriesListHash() => r'32661e9e309c7becb2dd9eb1e831ad6a78031cb3';

/// See also [categoriesList].
@ProviderFor(categoriesList)
final categoriesListProvider =
    AutoDisposeFutureProvider<List<CategoryEntity>>.internal(
  categoriesList,
  name: r'categoriesListProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$categoriesListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CategoriesListRef = AutoDisposeFutureProviderRef<List<CategoryEntity>>;
String _$areasListHash() => r'ff81f10dc4d59b1973c1e3dd2d6c5f390a3ee694';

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

/// See also [areasList].
@ProviderFor(areasList)
const areasListProvider = AreasListFamily();

/// See also [areasList].
class AreasListFamily extends Family<AsyncValue<List<AreaEntity>>> {
  /// See also [areasList].
  const AreasListFamily();

  /// See also [areasList].
  AreasListProvider call({
    String? city,
  }) {
    return AreasListProvider(
      city: city,
    );
  }

  @override
  AreasListProvider getProviderOverride(
    covariant AreasListProvider provider,
  ) {
    return call(
      city: provider.city,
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
  String? get name => r'areasListProvider';
}

/// See also [areasList].
class AreasListProvider extends AutoDisposeFutureProvider<List<AreaEntity>> {
  /// See also [areasList].
  AreasListProvider({
    String? city,
  }) : this._internal(
          (ref) => areasList(
            ref as AreasListRef,
            city: city,
          ),
          from: areasListProvider,
          name: r'areasListProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$areasListHash,
          dependencies: AreasListFamily._dependencies,
          allTransitiveDependencies: AreasListFamily._allTransitiveDependencies,
          city: city,
        );

  AreasListProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.city,
  }) : super.internal();

  final String? city;

  @override
  Override overrideWith(
    FutureOr<List<AreaEntity>> Function(AreasListRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AreasListProvider._internal(
        (ref) => create(ref as AreasListRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        city: city,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<AreaEntity>> createElement() {
    return _AreasListProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AreasListProvider && other.city == city;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, city.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AreasListRef on AutoDisposeFutureProviderRef<List<AreaEntity>> {
  /// The parameter `city` of this provider.
  String? get city;
}

class _AreasListProviderElement
    extends AutoDisposeFutureProviderElement<List<AreaEntity>>
    with AreasListRef {
  _AreasListProviderElement(super.provider);

  @override
  String? get city => (origin as AreasListProvider).city;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
