// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paginated_jobs_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PaginatedJobsDto _$PaginatedJobsDtoFromJson(Map<String, dynamic> json) {
  return _PaginatedJobsDto.fromJson(json);
}

/// @nodoc
mixin _$PaginatedJobsDto {
  int get count => throw _privateConstructorUsedError;
  String? get next => throw _privateConstructorUsedError;
  String? get previous => throw _privateConstructorUsedError;
  List<JobDto> get results => throw _privateConstructorUsedError;

  /// Serializes this PaginatedJobsDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PaginatedJobsDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PaginatedJobsDtoCopyWith<PaginatedJobsDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PaginatedJobsDtoCopyWith<$Res> {
  factory $PaginatedJobsDtoCopyWith(
          PaginatedJobsDto value, $Res Function(PaginatedJobsDto) then) =
      _$PaginatedJobsDtoCopyWithImpl<$Res, PaginatedJobsDto>;
  @useResult
  $Res call({int count, String? next, String? previous, List<JobDto> results});
}

/// @nodoc
class _$PaginatedJobsDtoCopyWithImpl<$Res, $Val extends PaginatedJobsDto>
    implements $PaginatedJobsDtoCopyWith<$Res> {
  _$PaginatedJobsDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PaginatedJobsDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? count = null,
    Object? next = freezed,
    Object? previous = freezed,
    Object? results = null,
  }) {
    return _then(_value.copyWith(
      count: null == count
          ? _value.count
          : count // ignore: cast_nullable_to_non_nullable
              as int,
      next: freezed == next
          ? _value.next
          : next // ignore: cast_nullable_to_non_nullable
              as String?,
      previous: freezed == previous
          ? _value.previous
          : previous // ignore: cast_nullable_to_non_nullable
              as String?,
      results: null == results
          ? _value.results
          : results // ignore: cast_nullable_to_non_nullable
              as List<JobDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PaginatedJobsDtoImplCopyWith<$Res>
    implements $PaginatedJobsDtoCopyWith<$Res> {
  factory _$$PaginatedJobsDtoImplCopyWith(_$PaginatedJobsDtoImpl value,
          $Res Function(_$PaginatedJobsDtoImpl) then) =
      __$$PaginatedJobsDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int count, String? next, String? previous, List<JobDto> results});
}

/// @nodoc
class __$$PaginatedJobsDtoImplCopyWithImpl<$Res>
    extends _$PaginatedJobsDtoCopyWithImpl<$Res, _$PaginatedJobsDtoImpl>
    implements _$$PaginatedJobsDtoImplCopyWith<$Res> {
  __$$PaginatedJobsDtoImplCopyWithImpl(_$PaginatedJobsDtoImpl _value,
      $Res Function(_$PaginatedJobsDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of PaginatedJobsDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? count = null,
    Object? next = freezed,
    Object? previous = freezed,
    Object? results = null,
  }) {
    return _then(_$PaginatedJobsDtoImpl(
      count: null == count
          ? _value.count
          : count // ignore: cast_nullable_to_non_nullable
              as int,
      next: freezed == next
          ? _value.next
          : next // ignore: cast_nullable_to_non_nullable
              as String?,
      previous: freezed == previous
          ? _value.previous
          : previous // ignore: cast_nullable_to_non_nullable
              as String?,
      results: null == results
          ? _value._results
          : results // ignore: cast_nullable_to_non_nullable
              as List<JobDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PaginatedJobsDtoImpl extends _PaginatedJobsDto {
  const _$PaginatedJobsDtoImpl(
      {required this.count,
      this.next,
      this.previous,
      final List<JobDto> results = const []})
      : _results = results,
        super._();

  factory _$PaginatedJobsDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$PaginatedJobsDtoImplFromJson(json);

  @override
  final int count;
  @override
  final String? next;
  @override
  final String? previous;
  final List<JobDto> _results;
  @override
  @JsonKey()
  List<JobDto> get results {
    if (_results is EqualUnmodifiableListView) return _results;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_results);
  }

  @override
  String toString() {
    return 'PaginatedJobsDto(count: $count, next: $next, previous: $previous, results: $results)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PaginatedJobsDtoImpl &&
            (identical(other.count, count) || other.count == count) &&
            (identical(other.next, next) || other.next == next) &&
            (identical(other.previous, previous) ||
                other.previous == previous) &&
            const DeepCollectionEquality().equals(other._results, _results));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, count, next, previous,
      const DeepCollectionEquality().hash(_results));

  /// Create a copy of PaginatedJobsDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PaginatedJobsDtoImplCopyWith<_$PaginatedJobsDtoImpl> get copyWith =>
      __$$PaginatedJobsDtoImplCopyWithImpl<_$PaginatedJobsDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PaginatedJobsDtoImplToJson(
      this,
    );
  }
}

abstract class _PaginatedJobsDto extends PaginatedJobsDto {
  const factory _PaginatedJobsDto(
      {required final int count,
      final String? next,
      final String? previous,
      final List<JobDto> results}) = _$PaginatedJobsDtoImpl;
  const _PaginatedJobsDto._() : super._();

  factory _PaginatedJobsDto.fromJson(Map<String, dynamic> json) =
      _$PaginatedJobsDtoImpl.fromJson;

  @override
  int get count;
  @override
  String? get next;
  @override
  String? get previous;
  @override
  List<JobDto> get results;

  /// Create a copy of PaginatedJobsDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PaginatedJobsDtoImplCopyWith<_$PaginatedJobsDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
