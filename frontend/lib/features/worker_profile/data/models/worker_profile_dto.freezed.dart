// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'worker_profile_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WorkerProfileDto _$WorkerProfileDtoFromJson(Map<String, dynamic> json) {
  return _WorkerProfileDto.fromJson(json);
}

/// @nodoc
mixin _$WorkerProfileDto {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  String get bio => throw _privateConstructorUsedError;
  @JsonKey(name: 'experience_years')
  int get experienceYears => throw _privateConstructorUsedError;
  @JsonKey(name: 'profile_photo')
  String? get profilePhoto => throw _privateConstructorUsedError;
  List<CategoryDto> get categories => throw _privateConstructorUsedError;
  List<AreaDto> get areas => throw _privateConstructorUsedError;
  @JsonKey(name: 'cnic_number')
  String get cnicNumber => throw _privateConstructorUsedError;
  @JsonKey(name: 'cnic_front')
  String? get cnicFront => throw _privateConstructorUsedError;
  @JsonKey(name: 'cnic_back')
  String? get cnicBack => throw _privateConstructorUsedError;
  @JsonKey(name: 'business_photo')
  String? get businessPhoto => throw _privateConstructorUsedError;
  @JsonKey(name: 'verification_status')
  String get verificationStatus => throw _privateConstructorUsedError;
  @JsonKey(name: 'rejection_reason')
  String get rejectionReason => throw _privateConstructorUsedError;
  String get tier => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_avg', fromJson: _toDouble)
  double get ratingAvg => throw _privateConstructorUsedError;
  @JsonKey(name: 'rating_count')
  int get ratingCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'jobs_completed')
  int get jobsCompleted => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_available')
  bool get isAvailable => throw _privateConstructorUsedError;

  /// Serializes this WorkerProfileDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WorkerProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WorkerProfileDtoCopyWith<WorkerProfileDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WorkerProfileDtoCopyWith<$Res> {
  factory $WorkerProfileDtoCopyWith(
          WorkerProfileDto value, $Res Function(WorkerProfileDto) then) =
      _$WorkerProfileDtoCopyWithImpl<$Res, WorkerProfileDto>;
  @useResult
  $Res call(
      {int id,
      String name,
      String phone,
      String bio,
      @JsonKey(name: 'experience_years') int experienceYears,
      @JsonKey(name: 'profile_photo') String? profilePhoto,
      List<CategoryDto> categories,
      List<AreaDto> areas,
      @JsonKey(name: 'cnic_number') String cnicNumber,
      @JsonKey(name: 'cnic_front') String? cnicFront,
      @JsonKey(name: 'cnic_back') String? cnicBack,
      @JsonKey(name: 'business_photo') String? businessPhoto,
      @JsonKey(name: 'verification_status') String verificationStatus,
      @JsonKey(name: 'rejection_reason') String rejectionReason,
      String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toDouble) double ratingAvg,
      @JsonKey(name: 'rating_count') int ratingCount,
      @JsonKey(name: 'jobs_completed') int jobsCompleted,
      @JsonKey(name: 'is_available') bool isAvailable});
}

/// @nodoc
class _$WorkerProfileDtoCopyWithImpl<$Res, $Val extends WorkerProfileDto>
    implements $WorkerProfileDtoCopyWith<$Res> {
  _$WorkerProfileDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WorkerProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? phone = null,
    Object? bio = null,
    Object? experienceYears = null,
    Object? profilePhoto = freezed,
    Object? categories = null,
    Object? areas = null,
    Object? cnicNumber = null,
    Object? cnicFront = freezed,
    Object? cnicBack = freezed,
    Object? businessPhoto = freezed,
    Object? verificationStatus = null,
    Object? rejectionReason = null,
    Object? tier = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? jobsCompleted = null,
    Object? isAvailable = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      bio: null == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String,
      experienceYears: null == experienceYears
          ? _value.experienceYears
          : experienceYears // ignore: cast_nullable_to_non_nullable
              as int,
      profilePhoto: freezed == profilePhoto
          ? _value.profilePhoto
          : profilePhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      categories: null == categories
          ? _value.categories
          : categories // ignore: cast_nullable_to_non_nullable
              as List<CategoryDto>,
      areas: null == areas
          ? _value.areas
          : areas // ignore: cast_nullable_to_non_nullable
              as List<AreaDto>,
      cnicNumber: null == cnicNumber
          ? _value.cnicNumber
          : cnicNumber // ignore: cast_nullable_to_non_nullable
              as String,
      cnicFront: freezed == cnicFront
          ? _value.cnicFront
          : cnicFront // ignore: cast_nullable_to_non_nullable
              as String?,
      cnicBack: freezed == cnicBack
          ? _value.cnicBack
          : cnicBack // ignore: cast_nullable_to_non_nullable
              as String?,
      businessPhoto: freezed == businessPhoto
          ? _value.businessPhoto
          : businessPhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      verificationStatus: null == verificationStatus
          ? _value.verificationStatus
          : verificationStatus // ignore: cast_nullable_to_non_nullable
              as String,
      rejectionReason: null == rejectionReason
          ? _value.rejectionReason
          : rejectionReason // ignore: cast_nullable_to_non_nullable
              as String,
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
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WorkerProfileDtoImplCopyWith<$Res>
    implements $WorkerProfileDtoCopyWith<$Res> {
  factory _$$WorkerProfileDtoImplCopyWith(_$WorkerProfileDtoImpl value,
          $Res Function(_$WorkerProfileDtoImpl) then) =
      __$$WorkerProfileDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String phone,
      String bio,
      @JsonKey(name: 'experience_years') int experienceYears,
      @JsonKey(name: 'profile_photo') String? profilePhoto,
      List<CategoryDto> categories,
      List<AreaDto> areas,
      @JsonKey(name: 'cnic_number') String cnicNumber,
      @JsonKey(name: 'cnic_front') String? cnicFront,
      @JsonKey(name: 'cnic_back') String? cnicBack,
      @JsonKey(name: 'business_photo') String? businessPhoto,
      @JsonKey(name: 'verification_status') String verificationStatus,
      @JsonKey(name: 'rejection_reason') String rejectionReason,
      String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toDouble) double ratingAvg,
      @JsonKey(name: 'rating_count') int ratingCount,
      @JsonKey(name: 'jobs_completed') int jobsCompleted,
      @JsonKey(name: 'is_available') bool isAvailable});
}

/// @nodoc
class __$$WorkerProfileDtoImplCopyWithImpl<$Res>
    extends _$WorkerProfileDtoCopyWithImpl<$Res, _$WorkerProfileDtoImpl>
    implements _$$WorkerProfileDtoImplCopyWith<$Res> {
  __$$WorkerProfileDtoImplCopyWithImpl(_$WorkerProfileDtoImpl _value,
      $Res Function(_$WorkerProfileDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of WorkerProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? phone = null,
    Object? bio = null,
    Object? experienceYears = null,
    Object? profilePhoto = freezed,
    Object? categories = null,
    Object? areas = null,
    Object? cnicNumber = null,
    Object? cnicFront = freezed,
    Object? cnicBack = freezed,
    Object? businessPhoto = freezed,
    Object? verificationStatus = null,
    Object? rejectionReason = null,
    Object? tier = null,
    Object? ratingAvg = null,
    Object? ratingCount = null,
    Object? jobsCompleted = null,
    Object? isAvailable = null,
  }) {
    return _then(_$WorkerProfileDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      bio: null == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String,
      experienceYears: null == experienceYears
          ? _value.experienceYears
          : experienceYears // ignore: cast_nullable_to_non_nullable
              as int,
      profilePhoto: freezed == profilePhoto
          ? _value.profilePhoto
          : profilePhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      categories: null == categories
          ? _value._categories
          : categories // ignore: cast_nullable_to_non_nullable
              as List<CategoryDto>,
      areas: null == areas
          ? _value._areas
          : areas // ignore: cast_nullable_to_non_nullable
              as List<AreaDto>,
      cnicNumber: null == cnicNumber
          ? _value.cnicNumber
          : cnicNumber // ignore: cast_nullable_to_non_nullable
              as String,
      cnicFront: freezed == cnicFront
          ? _value.cnicFront
          : cnicFront // ignore: cast_nullable_to_non_nullable
              as String?,
      cnicBack: freezed == cnicBack
          ? _value.cnicBack
          : cnicBack // ignore: cast_nullable_to_non_nullable
              as String?,
      businessPhoto: freezed == businessPhoto
          ? _value.businessPhoto
          : businessPhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      verificationStatus: null == verificationStatus
          ? _value.verificationStatus
          : verificationStatus // ignore: cast_nullable_to_non_nullable
              as String,
      rejectionReason: null == rejectionReason
          ? _value.rejectionReason
          : rejectionReason // ignore: cast_nullable_to_non_nullable
              as String,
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
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WorkerProfileDtoImpl extends _WorkerProfileDto {
  const _$WorkerProfileDtoImpl(
      {required this.id,
      this.name = '',
      this.phone = '',
      this.bio = '',
      @JsonKey(name: 'experience_years') this.experienceYears = 0,
      @JsonKey(name: 'profile_photo') this.profilePhoto,
      final List<CategoryDto> categories = const [],
      final List<AreaDto> areas = const [],
      @JsonKey(name: 'cnic_number') this.cnicNumber = '',
      @JsonKey(name: 'cnic_front') this.cnicFront,
      @JsonKey(name: 'cnic_back') this.cnicBack,
      @JsonKey(name: 'business_photo') this.businessPhoto,
      @JsonKey(name: 'verification_status') this.verificationStatus = 'pending',
      @JsonKey(name: 'rejection_reason') this.rejectionReason = '',
      this.tier = 'new',
      @JsonKey(name: 'rating_avg', fromJson: _toDouble) this.ratingAvg = 0.0,
      @JsonKey(name: 'rating_count') this.ratingCount = 0,
      @JsonKey(name: 'jobs_completed') this.jobsCompleted = 0,
      @JsonKey(name: 'is_available') this.isAvailable = true})
      : _categories = categories,
        _areas = areas,
        super._();

  factory _$WorkerProfileDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$WorkerProfileDtoImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String phone;
  @override
  @JsonKey()
  final String bio;
  @override
  @JsonKey(name: 'experience_years')
  final int experienceYears;
  @override
  @JsonKey(name: 'profile_photo')
  final String? profilePhoto;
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
  @JsonKey(name: 'cnic_number')
  final String cnicNumber;
  @override
  @JsonKey(name: 'cnic_front')
  final String? cnicFront;
  @override
  @JsonKey(name: 'cnic_back')
  final String? cnicBack;
  @override
  @JsonKey(name: 'business_photo')
  final String? businessPhoto;
  @override
  @JsonKey(name: 'verification_status')
  final String verificationStatus;
  @override
  @JsonKey(name: 'rejection_reason')
  final String rejectionReason;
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
  @JsonKey(name: 'jobs_completed')
  final int jobsCompleted;
  @override
  @JsonKey(name: 'is_available')
  final bool isAvailable;

  @override
  String toString() {
    return 'WorkerProfileDto(id: $id, name: $name, phone: $phone, bio: $bio, experienceYears: $experienceYears, profilePhoto: $profilePhoto, categories: $categories, areas: $areas, cnicNumber: $cnicNumber, cnicFront: $cnicFront, cnicBack: $cnicBack, businessPhoto: $businessPhoto, verificationStatus: $verificationStatus, rejectionReason: $rejectionReason, tier: $tier, ratingAvg: $ratingAvg, ratingCount: $ratingCount, jobsCompleted: $jobsCompleted, isAvailable: $isAvailable)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WorkerProfileDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.experienceYears, experienceYears) ||
                other.experienceYears == experienceYears) &&
            (identical(other.profilePhoto, profilePhoto) ||
                other.profilePhoto == profilePhoto) &&
            const DeepCollectionEquality()
                .equals(other._categories, _categories) &&
            const DeepCollectionEquality().equals(other._areas, _areas) &&
            (identical(other.cnicNumber, cnicNumber) ||
                other.cnicNumber == cnicNumber) &&
            (identical(other.cnicFront, cnicFront) ||
                other.cnicFront == cnicFront) &&
            (identical(other.cnicBack, cnicBack) ||
                other.cnicBack == cnicBack) &&
            (identical(other.businessPhoto, businessPhoto) ||
                other.businessPhoto == businessPhoto) &&
            (identical(other.verificationStatus, verificationStatus) ||
                other.verificationStatus == verificationStatus) &&
            (identical(other.rejectionReason, rejectionReason) ||
                other.rejectionReason == rejectionReason) &&
            (identical(other.tier, tier) || other.tier == tier) &&
            (identical(other.ratingAvg, ratingAvg) ||
                other.ratingAvg == ratingAvg) &&
            (identical(other.ratingCount, ratingCount) ||
                other.ratingCount == ratingCount) &&
            (identical(other.jobsCompleted, jobsCompleted) ||
                other.jobsCompleted == jobsCompleted) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        name,
        phone,
        bio,
        experienceYears,
        profilePhoto,
        const DeepCollectionEquality().hash(_categories),
        const DeepCollectionEquality().hash(_areas),
        cnicNumber,
        cnicFront,
        cnicBack,
        businessPhoto,
        verificationStatus,
        rejectionReason,
        tier,
        ratingAvg,
        ratingCount,
        jobsCompleted,
        isAvailable
      ]);

  /// Create a copy of WorkerProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WorkerProfileDtoImplCopyWith<_$WorkerProfileDtoImpl> get copyWith =>
      __$$WorkerProfileDtoImplCopyWithImpl<_$WorkerProfileDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WorkerProfileDtoImplToJson(
      this,
    );
  }
}

abstract class _WorkerProfileDto extends WorkerProfileDto {
  const factory _WorkerProfileDto(
      {required final int id,
      final String name,
      final String phone,
      final String bio,
      @JsonKey(name: 'experience_years') final int experienceYears,
      @JsonKey(name: 'profile_photo') final String? profilePhoto,
      final List<CategoryDto> categories,
      final List<AreaDto> areas,
      @JsonKey(name: 'cnic_number') final String cnicNumber,
      @JsonKey(name: 'cnic_front') final String? cnicFront,
      @JsonKey(name: 'cnic_back') final String? cnicBack,
      @JsonKey(name: 'business_photo') final String? businessPhoto,
      @JsonKey(name: 'verification_status') final String verificationStatus,
      @JsonKey(name: 'rejection_reason') final String rejectionReason,
      final String tier,
      @JsonKey(name: 'rating_avg', fromJson: _toDouble) final double ratingAvg,
      @JsonKey(name: 'rating_count') final int ratingCount,
      @JsonKey(name: 'jobs_completed') final int jobsCompleted,
      @JsonKey(name: 'is_available')
      final bool isAvailable}) = _$WorkerProfileDtoImpl;
  const _WorkerProfileDto._() : super._();

  factory _WorkerProfileDto.fromJson(Map<String, dynamic> json) =
      _$WorkerProfileDtoImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  String get phone;
  @override
  String get bio;
  @override
  @JsonKey(name: 'experience_years')
  int get experienceYears;
  @override
  @JsonKey(name: 'profile_photo')
  String? get profilePhoto;
  @override
  List<CategoryDto> get categories;
  @override
  List<AreaDto> get areas;
  @override
  @JsonKey(name: 'cnic_number')
  String get cnicNumber;
  @override
  @JsonKey(name: 'cnic_front')
  String? get cnicFront;
  @override
  @JsonKey(name: 'cnic_back')
  String? get cnicBack;
  @override
  @JsonKey(name: 'business_photo')
  String? get businessPhoto;
  @override
  @JsonKey(name: 'verification_status')
  String get verificationStatus;
  @override
  @JsonKey(name: 'rejection_reason')
  String get rejectionReason;
  @override
  String get tier;
  @override
  @JsonKey(name: 'rating_avg', fromJson: _toDouble)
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

  /// Create a copy of WorkerProfileDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WorkerProfileDtoImplCopyWith<_$WorkerProfileDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
