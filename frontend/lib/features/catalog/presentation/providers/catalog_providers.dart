import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/dio_client.dart';
import 'package:mobile/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:mobile/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:mobile/features/catalog/domain/usecases/get_areas_usecase.dart';
import 'package:mobile/features/catalog/domain/usecases/get_categories_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'catalog_providers.g.dart';

@Riverpod(keepAlive: true)
CatalogRemoteDataSource catalogRemoteDataSource(Ref ref) {
  return CatalogRemoteDataSourceImpl(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
CatalogRepository catalogRepository(Ref ref) {
  return CatalogRepositoryImpl(ref.watch(catalogRemoteDataSourceProvider));
}

@riverpod
GetCategoriesUseCase getCategoriesUseCase(Ref ref) {
  return GetCategoriesUseCase(ref.watch(catalogRepositoryProvider));
}

@riverpod
GetAreasUseCase getAreasUseCase(Ref ref) {
  return GetAreasUseCase(ref.watch(catalogRepositoryProvider));
}

@riverpod
Future<List<CategoryEntity>> categoriesList(Ref ref) async {
  final result = await ref.watch(getCategoriesUseCaseProvider).call();
  return switch (result) {
    Success(:final data) => data,
    Error(:final failure) => throw failure,
  };
}

@riverpod
Future<List<AreaEntity>> areasList(Ref ref, {String? city}) async {
  final result = await ref.watch(getAreasUseCaseProvider).call(city: city);
  return switch (result) {
    Success(:final data) => data,
    Error(:final failure) => throw failure,
  };
}
