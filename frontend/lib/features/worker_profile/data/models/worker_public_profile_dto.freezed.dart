// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'worker_public_profile_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WorkerPublicProfileDto _$WorkerPublicProfileDtoFromJson(
    Map<String, dynamic> json) {
  return _WorkerPublicProfileDto.fromJson(json);
}

/// @nodoc
mixin _$WorkerPublicProfileDto {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_id')
  int get workerId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  @JsonKey(name: 'profile_photo')
  String? get profilePhoto => throw _privateConstructorUsedError;
  @JsonKey(name: 'business_photo')
  String? get businessPhoto => throw _privateConstructorUsedError;
  String get bio => throw _privateConstructorUsedError;
  @JsonKey(name: 'experience_years')
  int get experienceYears => throw _privateConstructorUsedError;
  String get tier => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_avg', fromJson: _toPublicDouble)
  double get ratingAvg => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_count')
  int get ratingCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'jobs_completed')
  int get jobsCompleted => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_available')
  bool get isAvailable => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_verified')
  bool get isVerified => throw _privateConstructorUsedError;
  List<CategoryDto> get categories => throw _privateConstructorUsedError;
  List<AreaDto> get areas => throw _privateConstructorUsedError;

  /// Serializes this WorkerPublicProfileDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WorkerPublicProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WorkerPublicProfileDtoCopyWith<WorkerPublicProfileDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WorkerPublicProfileDtoCopyWith<$Res> {
  factory $WorkerPublicProfileDtoCopyWith(WorkerPublicProfileDto value,
          $Res Function(WorkerPublicProfileDto) then) =
      _$WorkerPublicProfileDtoCopyWithImpl<$Res, WorkerPublicProfileDto>;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'worker_id') int workerId,
      String name,
      @JsonKey(name: 'profile_photo') String? profilePhoto,
      @JsonKey(name: 'business_photo') String? businessPhoto,
      String bio,
      @JsonKey(name: 'experience_years') int experienceYears,
      String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toPublicDouble) double ratingAvg,
      @JsonKey(name: 'rating_count') int ratingCount,
      @JsonKey(name: 'jobs_completed') int jobsCompleted,
      @JsonKey(name: 'is_available') bool isAvailable,
      @JsonKey(name: 'is_verified') bool isVerified,
      List<CategoryDto> categories,
      List<AreaDto> areas});
}

/// @nodoc
class _$WorkerPublicProfileDtoCopyWithImpl<$Res,
        $Val extends WorkerPublicProfileDto>
    implements $WorkerPublicProfileDtoCopyWith<$Res> {
  _$WorkerPublicProfileDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WorkerPublicProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? workerId = null,
    Object? name = null,
    Object? profilePhoto = freezed,
    Object? businessPhoto = freezed,
    Object? bio = null,
    Object? experienceYears = null,
    Object? tier = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? jobsCompleted = null,
    Object? isAvailable = null,
    Object? isVerified = null,
    Object? categories = null,
    Object? areas = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      profilePhoto: freezed == profilePhoto
          ? _value.profilePhoto
          : profilePhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      businessPhoto: freezed == businessPhoto
          ? _value.businessPhoto
          : businessPhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      bio: null == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String,
      experienceYears: null == experienceYears
          ? _value.experienceYears
          : experienceYears // ignore: cast_nullable_to_non_nullable
              as int,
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
      jobsCompleted: null == jobsCompleted
          ? _value.jobsCompleted
          : jobsCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      isVerified: null == isVerified
          ? _value.isVerified
          : isVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      categories: null == categories
          ? _value.categories
          : categories // ignore: cast_nullable_to_non_nullable
              as List<CategoryDto>,
      areas: null == areas
          ? _value.areas
          : areas // ignore: cast_nullable_to_non_nullable
              as List<AreaDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WorkerPublicProfileDtoImplCopyWith<$Res>
    implements $WorkerPublicProfileDtoCopyWith<$Res> {
  factory _$$WorkerPublicProfileDtoImplCopyWith(
          _$WorkerPublicProfileDtoImpl value,
          $Res Function(_$WorkerPublicProfileDtoImpl) then) =
      __$$WorkerPublicProfileDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'worker_id') int workerId,
      String name,
      @JsonKey(name: 'profile_photo') String? profilePhoto,
      @JsonKey(name: 'business_photo') String? businessPhoto,
      String bio,
      @JsonKey(name: 'experience_years') int experienceYears,
      String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toPublicDouble) double ratingAvg,
      @JsonKey(name: 'rating_count') int ratingCount,
      @JsonKey(name: 'jobs_completed') int jobsCompleted,
      @JsonKey(name: 'is_available') bool isAvailable,
      @JsonKey(name: 'is_verified') bool isVerified,
      List<CategoryDto> categories,
      List<AreaDto> areas});
}

/// @nodoc
class __$$WorkerPublicProfileDtoImplCopyWithImpl<$Res>
    extends _$WorkerPublicProfileDtoCopyWithImpl<$Res,
        _$WorkerPublicProfileDtoImpl>
    implements _$$WorkerPublicProfileDtoImplCopyWith<$Res> {
  __$$WorkerPublicProfileDtoImplCopyWithImpl(
      _$WorkerPublicProfileDtoImpl _value,
      $Res Function(_$WorkerPublicProfileDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of WorkerPublicProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? workerId = null,
    Object? name = null,
    Object? profilePhoto = freezed,
    Object? businessPhoto = freezed,
    Object? bio = null,
    Object? experienceYears = null,
    Object? tier = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? jobsCompleted = null,
    Object? isAvailable = null,
    Object? isVerified = null,
    Object? categories = null,
    Object? areas = null,
  }) {
    return _then(_$WorkerPublicProfileDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      profilePhoto: freezed == profilePhoto
          ? _value.profilePhoto
          : profilePhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      businessPhoto: freezed == businessPhoto
          ? _value.businessPhoto
          : businessPhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      bio: null == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String,
      experienceYears: null == experienceYears
          ? _value.experienceYears
          : experienceYears // ignore: cast_nullable_to_non_nullable
              as int,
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
      jobsCompleted: null == jobsCompleted
          ? _value.jobsCompleted
          : jobsCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      isVerified: null == isVerified
          ? _value.isVerified
          : isVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      categories: null == categories
          ? _value._categories
          : categories // ignore: cast_nullable_to_non_nullable
              as List<CategoryDto>,
      areas: null == areas
          ? _value._areas
          : areas // ignore: cast_nullable_to_non_nullable
              as List<AreaDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WorkerPublicProfileDtoImpl extends _WorkerPublicProfileDto {
  const _$WorkerPublicProfileDtoImpl(
      {required this.id,
      @JsonKey(name: 'worker_id') required this.workerId,
      this.name = '',
      @JsonKey(name: 'profile_photo') this.profilePhoto,
      @JsonKey(name: 'business_photo') this.businessPhoto,
      this.bio = '',
      @JsonKey(name: 'experience_years') this.experienceYears = 0,
      this.tier = 'new',
      @JsonKey(name: 'rating_avg', fromJson: _toPublicDouble)
      this.ratingAvg = 0.0,
      @JsonKey(name: 'rating_count') this.ratingCount = 0,
      @JsonKey(name: 'jobs_completed') this.jobsCompleted = 0,
      @JsonKey(name: 'is_available') this.isAvailable = true,
      @JsonKey(name: 'is_verified') this.isVerified = false,
      final List<CategoryDto> categories = const [],
      final List<AreaDto> areas = const []})
      : _categories = categories,
        _areas = areas,
        super._();

  factory _$WorkerPublicProfileDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$WorkerPublicProfileDtoImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'worker_id')
  final int workerId;
  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey(name: 'profile_photo')
  final String? profilePhoto;
  @override
  @JsonKey(name: 'business_photo')
  final String? businessPhoto;
  @override
  @JsonKey()
  final String bio;
  @override
  @JsonKey(name: 'experience_years')
  final int experienceYears;
  @override
  @JsonKey()
  final String tier;
  @override
  @JsonKey(name: 'rating_avg', fromJson: _toPublicDouble)
  final double ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  final int ratingCount;
  @override
  @JsonKey(name: 'jobs_completed')
  final int jobsCompleted;
  @override
  @JsonKey(name: 'is_available')
  final bool isAvailable;
  @override
  @JsonKey(name: 'is_verified')
  final bool isVerified;
  final List<CategoryDto> _categories;
  @override
  @JsonKey()
  List<CategoryDto> get categories {
    if (_categories is EqualUnmodifiableListView) return _categories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_categories);
  }

  final List<AreaDto> _areas;
  @override
  @JsonKey()
  List<AreaDto> get areas {
    if (_areas is EqualUnmodifiableListView) return _areas;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_areas);
  }

  @override
  String toString() {
    return 'WorkerPublicProfileDto(id: $id, workerId: $workerId, name: $name, profilePhoto: $profilePhoto, businessPhoto: $businessPhoto, bio: $bio, experienceYears: $experienceYears, tier: $tier, ratingAvg: $ratingAvg, ratingCount: $ratingCount, jobsCompleted: $jobsCompleted, isAvailable: $isAvailable, isVerified: $isVerified, categories: $categories, areas: $areas)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WorkerPublicProfileDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.workerId, workerId) ||
                other.workerId == workerId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.profilePhoto, profilePhoto) ||
                other.profilePhoto == profilePhoto) &&
            (identical(other.businessPhoto, businessPhoto) ||
                other.businessPhoto == businessPhoto) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.experienceYears, experienceYears) ||
                other.experienceYears == experienceYears) &&
            (identical(other.tier, tier) || other.tier == tier) &&
            (identical(other.ratingAvg, ratingAvg) ||
                other.ratingAvg == ratingAvg) &&
            (identical(other.ratingCount, ratingCount) ||
                other.ratingCount == ratingCount) &&
            (identical(other.jobsCompleted, jobsCompleted) ||
                other.jobsCompleted == jobsCompleted) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable) &&
            (identical(other.isVerified, isVerified) ||
                other.isVerified == isVerified) &&
            const DeepCollectionEquality()
                .equals(other._categories, _categories) &&
            const DeepCollectionEquality().equals(other._areas, _areas));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      workerId,
      name,
      profilePhoto,
      businessPhoto,
      bio,
      experienceYears,
      tier,
      ratingAvg,
      ratingCount,
      jobsCompleted,
      isAvailable,
      isVerified,
      const DeepCollectionEquality().hash(_categories),
      const DeepCollectionEquality().hash(_areas));

  /// Create a copy of WorkerPublicProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WorkerPublicProfileDtoImplCopyWith<_$WorkerPublicProfileDtoImpl>
      get copyWith => __$$WorkerPublicProfileDtoImplCopyWithImpl<
          _$WorkerPublicProfileDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WorkerPublicProfileDtoImplToJson(
      this,
    );
  }
}

abstract class _WorkerPublicProfileDto extends WorkerPublicProfileDto {
  const factory _WorkerPublicProfileDto(
      {required final int id,
      @JsonKey(name: 'worker_id') required final int workerId,
      final String name,
      @JsonKey(name: 'profile_photo') final String? profilePhoto,
      @JsonKey(name: 'business_photo') final String? businessPhoto,
      final String bio,
      @JsonKey(name: 'experience_years') final int experienceYears,
      final String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toPublicDouble)
      final double ratingAvg,
      @JsonKey(name: 'rating_count') final int ratingCount,
      @JsonKey(name: 'jobs_completed') final int jobsCompleted,
      @JsonKey(name: 'is_available') final bool isAvailable,
      @JsonKey(name: 'is_verified') final bool isVerified,
      final List<CategoryDto> categories,
      final List<AreaDto> areas}) = _$WorkerPublicProfileDtoImpl;
  const _WorkerPublicProfileDto._() : super._();

  factory _WorkerPublicProfileDto.fromJson(Map<String, dynamic> json) =
      _$WorkerPublicProfileDtoImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'worker_id')
  int get workerId;
  @override
  String get name;
  @override
  @JsonKey(name: 'profile_photo')
  String? get profilePhoto;
  @override
  @JsonKey(name: 'business_photo')
  String? get businessPhoto;
  @override
  String get bio;
  @override
  @JsonKey(name: 'experience_years')
  int get experienceYears;
  @override
  String get tier;
  @override
  @JsonKey(name: 'rating_avg', fromJson: _toPublicDouble)
  double get ratingAvg;
  @override
  @JsonKey(name: 'rating_count')
  int get ratingCount;
  @override
  @JsonKey(name: 'jobs_completed')
  int get jobsCompleted;
  @override
  @JsonKey(name: 'is_available')
  bool get isAvailable;
  @override
  @JsonKey(name: 'is_verified')
  bool get isVerified;
  @override
  List<CategoryDto> get categories;
  @override
  List<AreaDto> get areas;

  /// Create a copy of WorkerPublicProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WorkerPublicProfileDtoImplCopyWith<_$WorkerPublicProfileDtoImpl>
      get copyWith => throw _privateConstructorUsedError;
}
