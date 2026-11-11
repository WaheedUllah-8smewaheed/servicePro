import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';

part 'category_dto.freezed.dart';
part 'category_dto.g.dart';

@freezed
class CategoryDto with _$CategoryDto {
  const factory CategoryDto({
    required int id,
    required String name,
    @JsonKey(name: 'name_ur') @Default('') String nameUr,
    required String slug,
    String? icon,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _CategoryDto;

  const CategoryDto._();

  factory CategoryDto.fromJson(Map<String, dynamic> json) =>
      _$CategoryDtoFromJson(json);

  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      nameUr: nameUr,
      slug: slug,
      icon: icon,
      isActive: isActive,
    );
  }
}
