import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:mobile/features/catalog/data/models/area_dto.dart';
import 'package:mobile/features/catalog/data/models/category_dto.dart';
import 'package:mobile/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogRemoteDataSource extends Mock
    implements CatalogRemoteDataSource {}

void main() {
  late MockCatalogRemoteDataSource mockRemote;
  late CatalogRepositoryImpl repository;

  setUp(() {
    mockRemote = MockCatalogRemoteDataSource();
    repository = CatalogRepositoryImpl(mockRemote);
  });

  test('caches categories after first fetch unless forceRefresh is true',
      () async {
    when(() => mockRemote.getCategories()).thenAnswer(
      (_) async => const [
        CategoryDto(
          id: 1,
          name: 'Plumber',
          nameUr: 'پلمبر',
          slug: 'plumber',
        ),
      ],
    );

    final first = await repository.getCategories();
    final second = await repository.getCategories();

    expect(first.isSuccess, isTrue);
    expect(second.dataOrNull?.length, 1);
    verify(() => mockRemote.getCategories()).called(1);

    await repository.getCategories(forceRefresh: true);
    verify(() => mockRemote.getCategories()).called(1);
  });

  test('caches areas by city', () async {
    when(() => mockRemote.getAreas(city: 'Islamabad')).thenAnswer(
      (_) async => const [
        AreaDto(id: 1, city: 'Islamabad', name: 'F-7'),
      ],
    );

    final res1 = await repository.getAreas(city: 'Islamabad');
    final res2 = await repository.getAreas(city: 'Islamabad');

    expect(res1.dataOrNull?.first.name, 'F-7');
    expect(res2.dataOrNull?.first.name, 'F-7');
    verify(() => mockRemote.getAreas(city: 'Islamabad')).called(1);
  });
}
