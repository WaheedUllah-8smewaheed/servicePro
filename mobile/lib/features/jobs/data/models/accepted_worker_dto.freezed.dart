// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'accepted_worker_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AcceptedWorkerDto _$AcceptedWorkerDtoFromJson(Map<String, dynamic> json) {
  return _AcceptedWorkerDto.fromJson(json);
}

/// @nodoc
mixin _$AcceptedWorkerDto {
  @JsonKey(name: 'worker_id')
  int get workerId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String get tier => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_avg', fromJson: _toDouble)
  double get ratingAvg => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_count')
  int get ratingCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'agreed_price', fromJson: _toDouble)
  double get agreedPrice => throw _privateConstructorUsedError;
  @JsonKey(name: 'eta_text')
  String get etaText => throw _privateConstructorUsedError;

  /// Serializes this AcceptedWorkerDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AcceptedWorkerDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AcceptedWorkerDtoCopyWith<AcceptedWorkerDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AcceptedWorkerDtoCopyWith<$Res> {
  factory $AcceptedWorkerDtoCopyWith(
          AcceptedWorkerDto value, $Res Function(AcceptedWorkerDto) then) =
      _$AcceptedWorkerDtoCopyWithImpl<$Res, AcceptedWorkerDto>;
  @useResult
  $Res call(
      {@JsonKey(name: 'worker_id') int workerId,
      String name,
      String? phone,
      String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toDouble) double ratingAvg,
      @JsonKey(name: 'rating_count') int ratingCount,
      @JsonKey(name: 'agreed_price', fromJson: _toDouble) double agreedPrice,
      @JsonKey(name: 'eta_text') String etaText});
}

/// @nodoc
class _$AcceptedWorkerDtoCopyWithImpl<$Res, $Val extends AcceptedWorkerDto>
    implements $AcceptedWorkerDtoCopyWith<$Res> {
  _$AcceptedWorkerDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AcceptedWorkerDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workerId = null,
    Object? name = null,
    Object? phone = freezed,
    Object? tier = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? agreedPrice = null,
    Object? etaText = null,
  }) {
    return _then(_value.copyWith(
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      tier: null == tier
          ? _value.tier
          : tier // ignore: cast_nullable_to_non_nullable
              as String,
      ratingAvg: null == ratingAvg
          ? _value.ratingAvg
          : ratingAvg // ignore: cast_nullable_to_non_nullable
              as double,
      ratingCount: null == ratingCount
          ? _value.ratingCount
          : ratingCount // ignore: cast_nullable_to_non_nullable
              as int,
      agreedPrice: null == agreedPrice
          ? _value.agreedPrice
          : agreedPrice // ignore: cast_nullable_to_non_nullable
              as double,
      etaText: null == etaText
          ? _value.etaText
          : etaText // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AcceptedWorkerDtoImplCopyWith<$Res>
    implements $AcceptedWorkerDtoCopyWith<$Res> {
  factory _$$AcceptedWorkerDtoImplCopyWith(_$AcceptedWorkerDtoImpl value,
          $Res Function(_$AcceptedWorkerDtoImpl) then) =
      __$$AcceptedWorkerDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'worker_id') int workerId,
      String name,
      String? phone,
      String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toDouble) double ratingAvg,
      @JsonKey(name: 'rating_count') int ratingCount,
      @JsonKey(name: 'agreed_price', fromJson: _toDouble) double agreedPrice,
      @JsonKey(name: 'eta_text') String etaText});
}

/// @nodoc
class __$$AcceptedWorkerDtoImplCopyWithImpl<$Res>
    extends _$AcceptedWorkerDtoCopyWithImpl<$Res, _$AcceptedWorkerDtoImpl>
    implements _$$AcceptedWorkerDtoImplCopyWith<$Res> {
  __$$AcceptedWorkerDtoImplCopyWithImpl(_$AcceptedWorkerDtoImpl _value,
      $Res Function(_$AcceptedWorkerDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of AcceptedWorkerDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workerId = null,
    Object? name = null,
    Object? phone = freezed,
    Object? tier = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? agreedPrice = null,
    Object? etaText = null,
  }) {
    return _then(_$AcceptedWorkerDtoImpl(
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      tier: null == tier
          ? _value.tier
          : tier // ignore: cast_nullable_to_non_nullable
              as String,
      ratingAvg: null == ratingAvg
          ? _value.ratingAvg
          : ratingAvg // ignore: cast_nullable_to_non_nullable
              as double,
      ratingCount: null == ratingCount
          ? _value.ratingCount
          : ratingCount // ignore: cast_nullable_to_non_nullable
              as int,
      agreedPrice: null == agreedPrice
          ? _value.agreedPrice
          : agreedPrice // ignore: cast_nullable_to_non_nullable
              as double,
      etaText: null == etaText
          ? _value.etaText
          : etaText // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AcceptedWorkerDtoImpl extends _AcceptedWorkerDto {
  const _$AcceptedWorkerDtoImpl(
      {@JsonKey(name: 'worker_id') required this.workerId,
      this.name = '',
      this.phone,
      this.tier = 'new',
      @JsonKey(name: 'rating_avg', fromJson: _toDouble) this.ratingAvg = 0.0,
      @JsonKey(name: 'rating_count') this.ratingCount = 0,
      @JsonKey(name: 'agreed_price', fromJson: _toDouble)
      this.agreedPrice = 0.0,
      @JsonKey(name: 'eta_text') this.etaText = ''})
      : super._();

  factory _$AcceptedWorkerDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$AcceptedWorkerDtoImplFromJson(json);

  @override
  @JsonKey(name: 'worker_id')
  final int workerId;
  @override
  @JsonKey()
  final String name;
  @override
  final String? phone;
  @override
  @JsonKey()
  final String tier;
  @override
  @JsonKey(name: 'rating_avg', fromJson: _toDouble)
  final double ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  final int ratingCount;
  @override
  @JsonKey(name: 'agreed_price', fromJson: _toDouble)
  final double agreedPrice;
  @override
  @JsonKey(name: 'eta_text')
  final String etaText;

  @override
  String toString() {
    return 'AcceptedWorkerDto(workerId: $workerId, name: $name, phone: $phone, tier: $tier, ratingAvg: $ratingAvg, ratingCount: $ratingCount, agreedPrice: $agreedPrice, etaText: $etaText)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AcceptedWorkerDtoImpl &&
            (identical(other.workerId, workerId) ||
                other.workerId == workerId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.tier, tier) || other.tier == tier) &&
            (identical(other.ratingAvg, ratingAvg) ||
                other.ratingAvg == ratingAvg) &&
            (identical(other.ratingCount, ratingCount) ||
                other.ratingCount == ratingCount) &&
            (identical(other.agreedPrice, agreedPrice) ||
                other.agreedPrice == agreedPrice) &&
            (identical(other.etaText, etaText) || other.etaText == etaText));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, workerId, name, phone, tier,
      ratingAvg, ratingCount, agreedPrice, etaText);

  /// Create a copy of AcceptedWorkerDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AcceptedWorkerDtoImplCopyWith<_$AcceptedWorkerDtoImpl> get copyWith =>
      __$$AcceptedWorkerDtoImplCopyWithImpl<_$AcceptedWorkerDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AcceptedWorkerDtoImplToJson(
      this,
    );
  }
}

abstract class _AcceptedWorkerDto extends AcceptedWorkerDto {
  const factory _AcceptedWorkerDto(
      {@JsonKey(name: 'worker_id') required final int workerId,
      final String name,
      final String? phone,
      final String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toDouble) final double ratingAvg,
      @JsonKey(name: 'rating_count') final int ratingCount,
      @JsonKey(name: 'agreed_price', fromJson: _toDouble)
      final double agreedPrice,
      @JsonKey(name: 'eta_text')
      final String etaText}) = _$AcceptedWorkerDtoImpl;
  const _AcceptedWorkerDto._() : super._();

  factory _AcceptedWorkerDto.fromJson(Map<String, dynamic> json) =
      _$AcceptedWorkerDtoImpl.fromJson;

  @override
  @JsonKey(name: 'worker_id')
  int get workerId;
  @override
  String get name;
  @override
  String? get phone;
  @override
  String get tier;
  @override
  @JsonKey(name: 'rating_avg', fromJson: _toDouble)
  double get ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  int get ratingCount;
  @override
  @JsonKey(name: 'agreed_price', fromJson: _toDouble)
  double get agreedPrice;
  @override
  @JsonKey(name: 'eta_text')
  String get etaText;

  /// Create a copy of AcceptedWorkerDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AcceptedWorkerDtoImplCopyWith<_$AcceptedWorkerDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
