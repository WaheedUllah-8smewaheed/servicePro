import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/catalog/data/models/area_dto.dart';
import 'package:mobile/features/catalog/data/models/category_dto.dart';

abstract interface class CatalogRemoteDataSource {
  Future<List<CategoryDto>> getCategories();
  Future<List<AreaDto>> getAreas({String? city});
}

class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  const CatalogRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<CategoryDto>> getCategories() async {
    final response = await _dio.get<List<dynamic>>(ApiEndpoints.categories);
    final list = response.data ?? <dynamic>[];
    return list
        .map((e) => CategoryDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AreaDto>> getAreas({String? city}) async {
    final response = await _dio.get<List<dynamic>>(
      ApiEndpoints.areas,
      queryParameters: city != null && city.isNotEmpty ? {'city': city} : null,
    );
    final list = response.data ?? <dynamic>[];
    return list
        .map((e) => AreaDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
