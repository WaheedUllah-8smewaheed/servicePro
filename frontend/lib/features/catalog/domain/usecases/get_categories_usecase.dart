import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/catalog/domain/repositories/catalog_repository.dart';

class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Result<List<CategoryEntity>>> call({bool forceRefresh = false}) {
    return _repository.getCategories(forceRefresh: forceRefresh);
  }
}
