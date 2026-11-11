// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'area_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AreaDto _$AreaDtoFromJson(Map<String, dynamic> json) {
  return _AreaDto.fromJson(json);
}

/// @nodoc
mixin _$AreaDto {
  int get id => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_active')
  bool get isActive => throw _privateConstructorUsedError;

  /// Serializes this AreaDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AreaDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AreaDtoCopyWith<AreaDto> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AreaDtoCopyWith<$Res> {
  factory $AreaDtoCopyWith(AreaDto value, $Res Function(AreaDto) then) =
      _$AreaDtoCopyWithImpl<$Res, AreaDto>;
  @useResult
  $Res call(
      {int id,
      String city,
      String name,
      @JsonKey(name: 'is_active') bool isActive});
}

/// @nodoc
class _$AreaDtoCopyWithImpl<$Res, $Val extends AreaDto>
    implements $AreaDtoCopyWith<$Res> {
  _$AreaDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AreaDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? city = null,
    Object? name = null,
    Object? isActive = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AreaDtoImplCopyWith<$Res> implements $AreaDtoCopyWith<$Res> {
  factory _$$AreaDtoImplCopyWith(
          _$AreaDtoImpl value, $Res Function(_$AreaDtoImpl) then) =
      __$$AreaDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String city,
      String name,
      @JsonKey(name: 'is_active') bool isActive});
}

/// @nodoc
class __$$AreaDtoImplCopyWithImpl<$Res>
    extends _$AreaDtoCopyWithImpl<$Res, _$AreaDtoImpl>
    implements _$$AreaDtoImplCopyWith<$Res> {
  __$$AreaDtoImplCopyWithImpl(
      _$AreaDtoImpl _value, $Res Function(_$AreaDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of AreaDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? city = null,
    Object? name = null,
    Object? isActive = null,
  }) {
    return _then(_$AreaDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AreaDtoImpl extends _AreaDto {
  const _$AreaDtoImpl(
      {required this.id,
      required this.city,
      required this.name,
      @JsonKey(name: 'is_active') this.isActive = true})
      : super._();

  factory _$AreaDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$AreaDtoImplFromJson(json);

  @override
  final int id;
  @override
  final String city;
  @override
  final String name;
  @override
  @JsonKey(name: 'is_active')
  final bool isActive;

  @override
  String toString() {
    return 'AreaDto(id: $id, city: $city, name: $name, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AreaDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, city, name, isActive);

  /// Create a copy of AreaDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AreaDtoImplCopyWith<_$AreaDtoImpl> get copyWith =>
      __$$AreaDtoImplCopyWithImpl<_$AreaDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AreaDtoImplToJson(
      this,
    );
  }
}

abstract class _AreaDto extends AreaDto {
  const factory _AreaDto(
      {required final int id,
      required final String city,
      required final String name,
      @JsonKey(name: 'is_active') final bool isActive}) = _$AreaDtoImpl;
  const _AreaDto._() : super._();

  factory _AreaDto.fromJson(Map<String, dynamic> json) = _$AreaDtoImpl.fromJson;

  @override
  int get id;
  @override
  String get city;
  @override
  String get name;
  @override
  @JsonKey(name: 'is_active')
  bool get isActive;

  /// Create a copy of AreaDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AreaDtoImplCopyWith<_$AreaDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
