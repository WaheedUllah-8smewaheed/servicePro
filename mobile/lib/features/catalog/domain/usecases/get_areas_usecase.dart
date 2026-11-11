import 'package:mobile/core/error/result.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/repositories/catalog_repository.dart';

class GetAreasUseCase {
  const GetAreasUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Result<List<AreaEntity>>> call({
    String? city,
    bool forceRefresh = false,
  }) {
    return _repository.getAreas(city: city, forceRefresh: forceRefresh);
  }
}
