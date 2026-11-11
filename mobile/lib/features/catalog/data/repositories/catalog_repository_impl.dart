import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/network/error_mapper.dart';
import 'package:mobile/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/catalog/domain/repositories/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._remoteDataSource);

  final CatalogRemoteDataSource _remoteDataSource;

  List<CategoryEntity>? _cachedCategories;
  final Map<String, List<AreaEntity>> _cachedAreasByCity = {};

  @override
  Future<Result<List<CategoryEntity>>> getCategories({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedCategories != null) {
      return Success(_cachedCategories!);
    }
    try {
      final dtos = await _remoteDataSource.getCategories();
      final entities = dtos.map((e) => e.toEntity()).toList();
      _cachedCategories = entities;
      return Success(entities);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }

  @override
  Future<Result<List<AreaEntity>>> getAreas({
    String? city,
    bool forceRefresh = false,
  }) async {
    final cacheKey = city?.trim().toLowerCase() ?? '_all_';
    if (!forceRefresh && _cachedAreasByCity.containsKey(cacheKey)) {
      return Success(_cachedAreasByCity[cacheKey]!);
    }
    try {
      final dtos = await _remoteDataSource.getAreas(city: city);
      final entities = dtos.map((e) => e.toEntity()).toList();
      _cachedAreasByCity[cacheKey] = entities;
      return Success(entities);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
