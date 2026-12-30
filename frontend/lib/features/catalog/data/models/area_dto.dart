import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';

part 'area_dto.freezed.dart';
part 'area_dto.g.dart';

@freezed
class AreaDto with _$AreaDto {
  const factory AreaDto({
    required int id,
    required String city,
    required String name,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _AreaDto;

  const AreaDto._();

  factory AreaDto.fromJson(Map<String, dynamic> json) =>
      _$AreaDtoFromJson(json);

  AreaEntity toEntity() {
    return AreaEntity(
      id: id,
      city: city,
      name: name,
      isActive: isActive,
    );
  }
}
