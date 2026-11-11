import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';

abstract interface class CatalogRepository {
  Future<Result<List<CategoryEntity>>> getCategories(
      {bool forceRefresh = false});

  Future<Result<List<AreaEntity>>> getAreas({
    String? city,
    bool forceRefresh = false,
  });
}
