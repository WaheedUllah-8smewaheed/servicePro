// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

JobReviewSummaryDto _$JobReviewSummaryDtoFromJson(Map<String, dynamic> json) {
  return _JobReviewSummaryDto.fromJson(json);
}

/// @nodoc
mixin _$JobReviewSummaryDto {
  int get id => throw _privateConstructorUsedError;
  int get rating => throw _privateConstructorUsedError;
  String get comment => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this JobReviewSummaryDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of JobReviewSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $JobReviewSummaryDtoCopyWith<JobReviewSummaryDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $JobReviewSummaryDtoCopyWith<$Res> {
  factory $JobReviewSummaryDtoCopyWith(
          JobReviewSummaryDto value, $Res Function(JobReviewSummaryDto) then) =
      _$JobReviewSummaryDtoCopyWithImpl<$Res, JobReviewSummaryDto>;
  @useResult
  $Res call(
      {int id,
      int rating,
      String comment,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class _$JobReviewSummaryDtoCopyWithImpl<$Res, $Val extends JobReviewSummaryDto>
    implements $JobReviewSummaryDtoCopyWith<$Res> {
  _$JobReviewSummaryDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of JobReviewSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? rating = null,
    Object? comment = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      rating: null == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as int,
      comment: null == comment
          ? _value.comment
          : comment // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$JobReviewSummaryDtoImplCopyWith<$Res>
    implements $JobReviewSummaryDtoCopyWith<$Res> {
  factory _$$JobReviewSummaryDtoImplCopyWith(_$JobReviewSummaryDtoImpl value,
          $Res Function(_$JobReviewSummaryDtoImpl) then) =
      __$$JobReviewSummaryDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int rating,
      String comment,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class __$$JobReviewSummaryDtoImplCopyWithImpl<$Res>
    extends _$JobReviewSummaryDtoCopyWithImpl<$Res, _$JobReviewSummaryDtoImpl>
    implements _$$JobReviewSummaryDtoImplCopyWith<$Res> {
  __$$JobReviewSummaryDtoImplCopyWithImpl(_$JobReviewSummaryDtoImpl _value,
      $Res Function(_$JobReviewSummaryDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of JobReviewSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? rating = null,
    Object? comment = null,
    Object? createdAt = null,
  }) {
    return _then(_$JobReviewSummaryDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      rating: null == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as int,
      comment: null == comment
          ? _value.comment
          : comment // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$JobReviewSummaryDtoImpl extends _JobReviewSummaryDto {
  const _$JobReviewSummaryDtoImpl(
      {required this.id,
      required this.rating,
      this.comment = '',
      @JsonKey(name: 'created_at') required this.createdAt})
      : super._();

  factory _$JobReviewSummaryDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$JobReviewSummaryDtoImplFromJson(json);

  @override
  final int id;
  @override
  final int rating;
  @override
  @JsonKey()
  final String comment;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'JobReviewSummaryDto(id: $id, rating: $rating, comment: $comment, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$JobReviewSummaryDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.comment, comment) || other.comment == comment) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, rating, comment, createdAt);

  /// Create a copy of JobReviewSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$JobReviewSummaryDtoImplCopyWith<_$JobReviewSummaryDtoImpl> get copyWith =>
      __$$JobReviewSummaryDtoImplCopyWithImpl<_$JobReviewSummaryDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$JobReviewSummaryDtoImplToJson(
      this,
    );
  }
}

abstract class _JobReviewSummaryDto extends JobReviewSummaryDto {
  const factory _JobReviewSummaryDto(
          {required final int id,
          required final int rating,
          final String comment,
          @JsonKey(name: 'created_at') required final DateTime createdAt}) =
      _$JobReviewSummaryDtoImpl;
  const _JobReviewSummaryDto._() : super._();

  factory _JobReviewSummaryDto.fromJson(Map<String, dynamic> json) =
      _$JobReviewSummaryDtoImpl.fromJson;

  @override
  int get id;
  @override
  int get rating;
  @override
  String get comment;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of JobReviewSummaryDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$JobReviewSummaryDtoImplCopyWith<_$JobReviewSummaryDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

JobDto _$JobDtoFromJson(Map<String, dynamic> json) {
  return _JobDto.fromJson(json);
}

/// @nodoc
mixin _$JobDto {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'customer_name')
  String get customerName => throw _privateConstructorUsedError;
  @JsonKey(name: 'customer_phone')
  String? get customerPhone => throw _privateConstructorUsedError;
  CategoryDto get category => throw _privateConstructorUsedError;
  AreaDto get area => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'address_text')
  String get addressText => throw _privateConstructorUsedError;
  @JsonKey(name: 'preferred_time')
  String get preferredTime => throw _privateConstructorUsedError;
  @JsonKey(name: 'budget_min', fromJson: _toNullableDouble)
  double? get budgetMin => throw _privateConstructorUsedError;
  @JsonKey(name: 'budget_max', fromJson: _toNullableDouble)
  double? get budgetMax => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'offers_count')
  int get offersCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'accepted_offer_id')
  int? get acceptedOfferId => throw _privateConstructorUsedError;
  @JsonKey(name: 'accepted_worker')
  AcceptedWorkerDto? get acceptedWorker => throw _privateConstructorUsedError;
  JobReviewSummaryDto? get review => throw _privateConstructorUsedError;
  List<JobImageDto> get images => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'completed_at')
  DateTime? get completedAt => throw _privateConstructorUsedError;

  /// Serializes this JobDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $JobDtoCopyWith<JobDto> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $JobDtoCopyWith<$Res> {
  factory $JobDtoCopyWith(JobDto value, $Res Function(JobDto) then) =
      _$JobDtoCopyWithImpl<$Res, JobDto>;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'customer_name') String customerName,
      @JsonKey(name: 'customer_phone') String? customerPhone,
      CategoryDto category,
      AreaDto area,
      String title,
      String description,
      @JsonKey(name: 'address_text') String addressText,
      @JsonKey(name: 'preferred_time') String preferredTime,
      @JsonKey(name: 'budget_min', fromJson: _toNullableDouble)
      double? budgetMin,
      @JsonKey(name: 'budget_max', fromJson: _toNullableDouble)
      double? budgetMax,
      String status,
      @JsonKey(name: 'offers_count') int offersCount,
      @JsonKey(name: 'accepted_offer_id') int? acceptedOfferId,
      @JsonKey(name: 'accepted_worker') AcceptedWorkerDto? acceptedWorker,
      JobReviewSummaryDto? review,
      List<JobImageDto> images,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt,
      @JsonKey(name: 'completed_at') DateTime? completedAt});

  $CategoryDtoCopyWith<$Res> get category;
  $AreaDtoCopyWith<$Res> get area;
  $AcceptedWorkerDtoCopyWith<$Res>? get acceptedWorker;
  $JobReviewSummaryDtoCopyWith<$Res>? get review;
}

/// @nodoc
class _$JobDtoCopyWithImpl<$Res, $Val extends JobDto>
    implements $JobDtoCopyWith<$Res> {
  _$JobDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerName = null,
    Object? customerPhone = freezed,
    Object? category = null,
    Object? area = null,
    Object? title = null,
    Object? description = null,
    Object? addressText = null,
    Object? preferredTime = null,
    Object? budgetMin = freezed,
    Object? budgetMax = freezed,
    Object? status = null,
    Object? offersCount = null,
    Object? acceptedOfferId = freezed,
    Object? acceptedWorker = freezed,
    Object? review = freezed,
    Object? images = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? completedAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      customerName: null == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String,
      customerPhone: freezed == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as CategoryDto,
      area: null == area
          ? _value.area
          : area // ignore: cast_nullable_to_non_nullable
              as AreaDto,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      addressText: null == addressText
          ? _value.addressText
          : addressText // ignore: cast_nullable_to_non_nullable
              as String,
      preferredTime: null == preferredTime
          ? _value.preferredTime
          : preferredTime // ignore: cast_nullable_to_non_nullable
              as String,
      budgetMin: freezed == budgetMin
          ? _value.budgetMin
          : budgetMin // ignore: cast_nullable_to_non_nullable
              as double?,
      budgetMax: freezed == budgetMax
          ? _value.budgetMax
          : budgetMax // ignore: cast_nullable_to_non_nullable
              as double?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      offersCount: null == offersCount
          ? _value.offersCount
          : offersCount // ignore: cast_nullable_to_non_nullable
              as int,
      acceptedOfferId: freezed == acceptedOfferId
          ? _value.acceptedOfferId
          : acceptedOfferId // ignore: cast_nullable_to_non_nullable
              as int?,
      acceptedWorker: freezed == acceptedWorker
          ? _value.acceptedWorker
          : acceptedWorker // ignore: cast_nullable_to_non_nullable
              as AcceptedWorkerDto?,
      review: freezed == review
          ? _value.review
          : review // ignore: cast_nullable_to_non_nullable
              as JobReviewSummaryDto?,
      images: null == images
          ? _value.images
          : images // ignore: cast_nullable_to_non_nullable
              as List<JobImageDto>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CategoryDtoCopyWith<$Res> get category {
    return $CategoryDtoCopyWith<$Res>(_value.category, (value) {
      return _then(_value.copyWith(category: value) as $Val);
    });
  }

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AreaDtoCopyWith<$Res> get area {
    return $AreaDtoCopyWith<$Res>(_value.area, (value) {
      return _then(_value.copyWith(area: value) as $Val);
    });
  }

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AcceptedWorkerDtoCopyWith<$Res>? get acceptedWorker {
    if (_value.acceptedWorker == null) {
      return null;
    }

    return $AcceptedWorkerDtoCopyWith<$Res>(_value.acceptedWorker!, (value) {
      return _then(_value.copyWith(acceptedWorker: value) as $Val);
    });
  }

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $JobReviewSummaryDtoCopyWith<$Res>? get review {
    if (_value.review == null) {
      return null;
    }

    return $JobReviewSummaryDtoCopyWith<$Res>(_value.review!, (value) {
      return _then(_value.copyWith(review: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$JobDtoImplCopyWith<$Res> implements $JobDtoCopyWith<$Res> {
  factory _$$JobDtoImplCopyWith(
          _$JobDtoImpl value, $Res Function(_$JobDtoImpl) then) =
      __$$JobDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'customer_name') String customerName,
      @JsonKey(name: 'customer_phone') String? customerPhone,
      CategoryDto category,
      AreaDto area,
      String title,
      String description,
      @JsonKey(name: 'address_text') String addressText,
      @JsonKey(name: 'preferred_time') String preferredTime,
      @JsonKey(name: 'budget_min', fromJson: _toNullableDouble)
      double? budgetMin,
      @JsonKey(name: 'budget_max', fromJson: _toNullableDouble)
      double? budgetMax,
      String status,
      @JsonKey(name: 'offers_count') int offersCount,
      @JsonKey(name: 'accepted_offer_id') int? acceptedOfferId,
      @JsonKey(name: 'accepted_worker') AcceptedWorkerDto? acceptedWorker,
      JobReviewSummaryDto? review,
      List<JobImageDto> images,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime updatedAt,
      @JsonKey(name: 'completed_at') DateTime? completedAt});

  @override
  $CategoryDtoCopyWith<$Res> get category;
  @override
  $AreaDtoCopyWith<$Res> get area;
  @override
  $AcceptedWorkerDtoCopyWith<$Res>? get acceptedWorker;
  @override
  $JobReviewSummaryDtoCopyWith<$Res>? get review;
}

/// @nodoc
class __$$JobDtoImplCopyWithImpl<$Res>
    extends _$JobDtoCopyWithImpl<$Res, _$JobDtoImpl>
    implements _$$JobDtoImplCopyWith<$Res> {
  __$$JobDtoImplCopyWithImpl(
      _$JobDtoImpl _value, $Res Function(_$JobDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerName = null,
    Object? customerPhone = freezed,
    Object? category = null,
    Object? area = null,
    Object? title = null,
    Object? description = null,
    Object? addressText = null,
    Object? preferredTime = null,
    Object? budgetMin = freezed,
    Object? budgetMax = freezed,
    Object? status = null,
    Object? offersCount = null,
    Object? acceptedOfferId = freezed,
    Object? acceptedWorker = freezed,
    Object? review = freezed,
    Object? images = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? completedAt = freezed,
  }) {
    return _then(_$JobDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      customerName: null == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String,
      customerPhone: freezed == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as CategoryDto,
      area: null == area
          ? _value.area
          : area // ignore: cast_nullable_to_non_nullable
              as AreaDto,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      addressText: null == addressText
          ? _value.addressText
          : addressText // ignore: cast_nullable_to_non_nullable
              as String,
      preferredTime: null == preferredTime
          ? _value.preferredTime
          : preferredTime // ignore: cast_nullable_to_non_nullable
              as String,
      budgetMin: freezed == budgetMin
          ? _value.budgetMin
          : budgetMin // ignore: cast_nullable_to_non_nullable
              as double?,
      budgetMax: freezed == budgetMax
          ? _value.budgetMax
          : budgetMax // ignore: cast_nullable_to_non_nullable
              as double?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      offersCount: null == offersCount
          ? _value.offersCount
          : offersCount // ignore: cast_nullable_to_non_nullable
              as int,
      acceptedOfferId: freezed == acceptedOfferId
          ? _value.acceptedOfferId
          : acceptedOfferId // ignore: cast_nullable_to_non_nullable
              as int?,
      acceptedWorker: freezed == acceptedWorker
          ? _value.acceptedWorker
          : acceptedWorker // ignore: cast_nullable_to_non_nullable
              as AcceptedWorkerDto?,
      review: freezed == review
          ? _value.review
          : review // ignore: cast_nullable_to_non_nullable
              as JobReviewSummaryDto?,
      images: null == images
          ? _value._images
          : images // ignore: cast_nullable_to_non_nullable
              as List<JobImageDto>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$JobDtoImpl extends _JobDto {
  const _$JobDtoImpl(
      {required this.id,
      @JsonKey(name: 'customer_name') this.customerName = '',
      @JsonKey(name: 'customer_phone') this.customerPhone,
      required this.category,
      required this.area,
      required this.title,
      required this.description,
      @JsonKey(name: 'address_text') required this.addressText,
      @JsonKey(name: 'preferred_time') this.preferredTime = '',
      @JsonKey(name: 'budget_min', fromJson: _toNullableDouble) this.budgetMin,
      @JsonKey(name: 'budget_max', fromJson: _toNullableDouble) this.budgetMax,
      required this.status,
      @JsonKey(name: 'offers_count') this.offersCount = 0,
      @JsonKey(name: 'accepted_offer_id') this.acceptedOfferId,
      @JsonKey(name: 'accepted_worker') this.acceptedWorker,
      this.review,
      final List<JobImageDto> images = const [],
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt,
      @JsonKey(name: 'completed_at') this.completedAt})
      : _images = images,
        super._();

  factory _$JobDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$JobDtoImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'customer_name')
  final String customerName;
  @override
  @JsonKey(name: 'customer_phone')
  final String? customerPhone;
  @override
  final CategoryDto category;
  @override
  final AreaDto area;
  @override
  final String title;
  @override
  final String description;
  @override
  @JsonKey(name: 'address_text')
  final String addressText;
  @override
  @JsonKey(name: 'preferred_time')
  final String preferredTime;
  @override
  @JsonKey(name: 'budget_min', fromJson: _toNullableDouble)
  final double? budgetMin;
  @override
  @JsonKey(name: 'budget_max', fromJson: _toNullableDouble)
  final double? budgetMax;
  @override
  final String status;
  @override
  @JsonKey(name: 'offers_count')
  final int offersCount;
  @override
  @JsonKey(name: 'accepted_offer_id')
  final int? acceptedOfferId;
  @override
  @JsonKey(name: 'accepted_worker')
  final AcceptedWorkerDto? acceptedWorker;
  @override
  final JobReviewSummaryDto? review;
  final List<JobImageDto> _images;
  @override
  @JsonKey()
  List<JobImageDto> get images {
    if (_images is EqualUnmodifiableListView) return _images;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_images);
  }

  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  @override
  @JsonKey(name: 'completed_at')
  final DateTime? completedAt;

  @override
  String toString() {
    return 'JobDto(id: $id, customerName: $customerName, customerPhone: $customerPhone, category: $category, area: $area, title: $title, description: $description, addressText: $addressText, preferredTime: $preferredTime, budgetMin: $budgetMin, budgetMax: $budgetMax, status: $status, offersCount: $offersCount, acceptedOfferId: $acceptedOfferId, acceptedWorker: $acceptedWorker, review: $review, images: $images, createdAt: $createdAt, updatedAt: $updatedAt, completedAt: $completedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$JobDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.customerPhone, customerPhone) ||
                other.customerPhone == customerPhone) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.area, area) || other.area == area) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.addressText, addressText) ||
                other.addressText == addressText) &&
            (identical(other.preferredTime, preferredTime) ||
                other.preferredTime == preferredTime) &&
            (identical(other.budgetMin, budgetMin) ||
                other.budgetMin == budgetMin) &&
            (identical(other.budgetMax, budgetMax) ||
                other.budgetMax == budgetMax) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.offersCount, offersCount) ||
                other.offersCount == offersCount) &&
            (identical(other.acceptedOfferId, acceptedOfferId) ||
                other.acceptedOfferId == acceptedOfferId) &&
            (identical(other.acceptedWorker, acceptedWorker) ||
                other.acceptedWorker == acceptedWorker) &&
            (identical(other.review, review) || other.review == review) &&
            const DeepCollectionEquality().equals(other._images, _images) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        customerName,
        customerPhone,
        category,
        area,
        title,
        description,
        addressText,
        preferredTime,
        budgetMin,
        budgetMax,
        status,
        offersCount,
        acceptedOfferId,
        acceptedWorker,
        review,
        const DeepCollectionEquality().hash(_images),
        createdAt,
        updatedAt,
        completedAt
      ]);

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$JobDtoImplCopyWith<_$JobDtoImpl> get copyWith =>
      __$$JobDtoImplCopyWithImpl<_$JobDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$JobDtoImplToJson(
      this,
    );
  }
}

abstract class _JobDto extends JobDto {
  const factory _JobDto(
      {required final int id,
      @JsonKey(name: 'customer_name') final String customerName,
      @JsonKey(name: 'customer_phone') final String? customerPhone,
      required final CategoryDto category,
      required final AreaDto area,
      required final String title,
      required final String description,
      @JsonKey(name: 'address_text') required final String addressText,
      @JsonKey(name: 'preferred_time') final String preferredTime,
      @JsonKey(name: 'budget_min', fromJson: _toNullableDouble)
      final double? budgetMin,
      @JsonKey(name: 'budget_max', fromJson: _toNullableDouble)
      final double? budgetMax,
      required final String status,
      @JsonKey(name: 'offers_count') final int offersCount,
      @JsonKey(name: 'accepted_offer_id') final int? acceptedOfferId,
      @JsonKey(name: 'accepted_worker') final AcceptedWorkerDto? acceptedWorker,
      final JobReviewSummaryDto? review,
      final List<JobImageDto> images,
      @JsonKey(name: 'created_at') required final DateTime createdAt,
      @JsonKey(name: 'updated_at') required final DateTime updatedAt,
      @JsonKey(name: 'completed_at')
      final DateTime? completedAt}) = _$JobDtoImpl;
  const _JobDto._() : super._();

  factory _JobDto.fromJson(Map<String, dynamic> json) = _$JobDtoImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'customer_name')
  String get customerName;
  @override
  @JsonKey(name: 'customer_phone')
  String? get customerPhone;
  @override
  CategoryDto get category;
  @override
  AreaDto get area;
  @override
  String get title;
  @override
  String get description;
  @override
  @JsonKey(name: 'address_text')
  String get addressText;
  @override
  @JsonKey(name: 'preferred_time')
  String get preferredTime;
  @override
  @JsonKey(name: 'budget_min', fromJson: _toNullableDouble)
  double? get budgetMin;
  @override
  @JsonKey(name: 'budget_max', fromJson: _toNullableDouble)
  double? get budgetMax;
  @override
  String get status;
  @override
  @JsonKey(name: 'offers_count')
  int get offersCount;
  @override
  @JsonKey(name: 'accepted_offer_id')
  int? get acceptedOfferId;
  @override
  @JsonKey(name: 'accepted_worker')
  AcceptedWorkerDto? get acceptedWorker;
  @override
  JobReviewSummaryDto? get review;
  @override
  List<JobImageDto> get images;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;
  @override
  @JsonKey(name: 'completed_at')
  DateTime? get completedAt;

  /// Create a copy of JobDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$JobDtoImplCopyWith<_$JobDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
