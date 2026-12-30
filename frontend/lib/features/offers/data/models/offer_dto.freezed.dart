// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'offer_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

OfferDto _$OfferDtoFromJson(Map<String, dynamic> json) {
  return _OfferDto.fromJson(json);
}

/// @nodoc
mixin _$OfferDto {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'job_id')
  int get jobId => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_id')
  int get workerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_name')
  String get workerName => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_phone')
  String? get workerPhone => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_photo')
  String? get workerPhoto => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_tier')
  String get workerTier => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_rating_avg', fromJson: _toOfferDouble)
  double get workerRatingAvg => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_rating_count')
  int get workerRatingCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_jobs_completed')
  int get workerJobsCompleted => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _toOfferDouble)
  double get price => throw _privateConstructorUsedError;
  @JsonKey(name: 'eta_text')
  String get etaText => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this OfferDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OfferDtoCopyWith<OfferDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OfferDtoCopyWith<$Res> {
  factory $OfferDtoCopyWith(OfferDto value, $Res Function(OfferDto) then) =
      _$OfferDtoCopyWithImpl<$Res, OfferDto>;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'job_id') int jobId,
      @JsonKey(name: 'worker_id') int workerId,
      @JsonKey(name: 'worker_name') String workerName,
      @JsonKey(name: 'worker_phone') String? workerPhone,
      @JsonKey(name: 'worker_photo') String? workerPhoto,
      @JsonKey(name: 'worker_tier') String workerTier,
      @JsonKey(name: 'worker_rating_avg', fromJson: _toOfferDouble)
      double workerRatingAvg,
      @JsonKey(name: 'worker_rating_count') int workerRatingCount,
      @JsonKey(name: 'worker_jobs_completed') int workerJobsCompleted,
      @JsonKey(fromJson: _toOfferDouble) double price,
      @JsonKey(name: 'eta_text') String etaText,
      String message,
      String status,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class _$OfferDtoCopyWithImpl<$Res, $Val extends OfferDto>
    implements $OfferDtoCopyWith<$Res> {
  _$OfferDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? workerId = null,
    Object? workerName = null,
    Object? workerPhone = freezed,
    Object? workerPhoto = freezed,
    Object? workerTier = null,
    Object? workerRatingAvg = null,
    Object? workerRatingCount = null,
    Object? workerJobsCompleted = null,
    Object? price = null,
    Object? etaText = null,
    Object? message = null,
    Object? status = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      jobId: null == jobId
          ? _value.jobId
          : jobId // ignore: cast_nullable_to_non_nullable
              as int,
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as int,
      workerName: null == workerName
          ? _value.workerName
          : workerName // ignore: cast_nullable_to_non_nullable
              as String,
      workerPhone: freezed == workerPhone
          ? _value.workerPhone
          : workerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      workerPhoto: freezed == workerPhoto
          ? _value.workerPhoto
          : workerPhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      workerTier: null == workerTier
          ? _value.workerTier
          : workerTier // ignore: cast_nullable_to_non_nullable
              as String,
      workerRatingAvg: null == workerRatingAvg
          ? _value.workerRatingAvg
          : workerRatingAvg // ignore: cast_nullable_to_non_nullable
              as double,
      workerRatingCount: null == workerRatingCount
          ? _value.workerRatingCount
          : workerRatingCount // ignore: cast_nullable_to_non_nullable
              as int,
      workerJobsCompleted: null == workerJobsCompleted
          ? _value.workerJobsCompleted
          : workerJobsCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      etaText: null == etaText
          ? _value.etaText
          : etaText // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OfferDtoImplCopyWith<$Res>
    implements $OfferDtoCopyWith<$Res> {
  factory _$$OfferDtoImplCopyWith(
          _$OfferDtoImpl value, $Res Function(_$OfferDtoImpl) then) =
      __$$OfferDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'job_id') int jobId,
      @JsonKey(name: 'worker_id') int workerId,
      @JsonKey(name: 'worker_name') String workerName,
      @JsonKey(name: 'worker_phone') String? workerPhone,
      @JsonKey(name: 'worker_photo') String? workerPhoto,
      @JsonKey(name: 'worker_tier') String workerTier,
      @JsonKey(name: 'worker_rating_avg', fromJson: _toOfferDouble)
      double workerRatingAvg,
      @JsonKey(name: 'worker_rating_count') int workerRatingCount,
      @JsonKey(name: 'worker_jobs_completed') int workerJobsCompleted,
      @JsonKey(fromJson: _toOfferDouble) double price,
      @JsonKey(name: 'eta_text') String etaText,
      String message,
      String status,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class __$$OfferDtoImplCopyWithImpl<$Res>
    extends _$OfferDtoCopyWithImpl<$Res, _$OfferDtoImpl>
    implements _$$OfferDtoImplCopyWith<$Res> {
  __$$OfferDtoImplCopyWithImpl(
      _$OfferDtoImpl _value, $Res Function(_$OfferDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? workerId = null,
    Object? workerName = null,
    Object? workerPhone = freezed,
    Object? workerPhoto = freezed,
    Object? workerTier = null,
    Object? workerRatingAvg = null,
    Object? workerRatingCount = null,
    Object? workerJobsCompleted = null,
    Object? price = null,
    Object? etaText = null,
    Object? message = null,
    Object? status = null,
    Object? createdAt = null,
  }) {
    return _then(_$OfferDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      jobId: null == jobId
          ? _value.jobId
          : jobId // ignore: cast_nullable_to_non_nullable
              as int,
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as int,
      workerName: null == workerName
          ? _value.workerName
          : workerName // ignore: cast_nullable_to_non_nullable
              as String,
      workerPhone: freezed == workerPhone
          ? _value.workerPhone
          : workerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      workerPhoto: freezed == workerPhoto
          ? _value.workerPhoto
          : workerPhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      workerTier: null == workerTier
          ? _value.workerTier
          : workerTier // ignore: cast_nullable_to_non_nullable
              as String,
      workerRatingAvg: null == workerRatingAvg
          ? _value.workerRatingAvg
          : workerRatingAvg // ignore: cast_nullable_to_non_nullable
              as double,
      workerRatingCount: null == workerRatingCount
          ? _value.workerRatingCount
          : workerRatingCount // ignore: cast_nullable_to_non_nullable
              as int,
      workerJobsCompleted: null == workerJobsCompleted
          ? _value.workerJobsCompleted
          : workerJobsCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      etaText: null == etaText
          ? _value.etaText
          : etaText // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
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
class _$OfferDtoImpl extends _OfferDto {
  const _$OfferDtoImpl(
      {required this.id,
      @JsonKey(name: 'job_id') required this.jobId,
      @JsonKey(name: 'worker_id') required this.workerId,
      @JsonKey(name: 'worker_name') this.workerName = '',
      @JsonKey(name: 'worker_phone') this.workerPhone,
      @JsonKey(name: 'worker_photo') this.workerPhoto,
      @JsonKey(name: 'worker_tier') this.workerTier = 'new',
      @JsonKey(name: 'worker_rating_avg', fromJson: _toOfferDouble)
      this.workerRatingAvg = 0.0,
      @JsonKey(name: 'worker_rating_count') this.workerRatingCount = 0,
      @JsonKey(name: 'worker_jobs_completed') this.workerJobsCompleted = 0,
      @JsonKey(fromJson: _toOfferDouble) this.price = 0.0,
      @JsonKey(name: 'eta_text') this.etaText = '',
      this.message = '',
      this.status = 'pending',
      @JsonKey(name: 'created_at') required this.createdAt})
      : super._();

  factory _$OfferDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$OfferDtoImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'job_id')
  final int jobId;
  @override
  @JsonKey(name: 'worker_id')
  final int workerId;
  @override
  @JsonKey(name: 'worker_name')
  final String workerName;
  @override
  @JsonKey(name: 'worker_phone')
  final String? workerPhone;
  @override
  @JsonKey(name: 'worker_photo')
  final String? workerPhoto;
  @override
  @JsonKey(name: 'worker_tier')
  final String workerTier;
  @override
  @JsonKey(name: 'worker_rating_avg', fromJson: _toOfferDouble)
  final double workerRatingAvg;
  @override
  @JsonKey(name: 'worker_rating_count')
  final int workerRatingCount;
  @override
  @JsonKey(name: 'worker_jobs_completed')
  final int workerJobsCompleted;
  @override
  @JsonKey(fromJson: _toOfferDouble)
  final double price;
  @override
  @JsonKey(name: 'eta_text')
  final String etaText;
  @override
  @JsonKey()
  final String message;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'OfferDto(id: $id, jobId: $jobId, workerId: $workerId, workerName: $workerName, workerPhone: $workerPhone, workerPhoto: $workerPhoto, workerTier: $workerTier, workerRatingAvg: $workerRatingAvg, workerRatingCount: $workerRatingCount, workerJobsCompleted: $workerJobsCompleted, price: $price, etaText: $etaText, message: $message, status: $status, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OfferDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.workerId, workerId) ||
                other.workerId == workerId) &&
            (identical(other.workerName, workerName) ||
                other.workerName == workerName) &&
            (identical(other.workerPhone, workerPhone) ||
                other.workerPhone == workerPhone) &&
            (identical(other.workerPhoto, workerPhoto) ||
                other.workerPhoto == workerPhoto) &&
            (identical(other.workerTier, workerTier) ||
                other.workerTier == workerTier) &&
            (identical(other.workerRatingAvg, workerRatingAvg) ||
                other.workerRatingAvg == workerRatingAvg) &&
            (identical(other.workerRatingCount, workerRatingCount) ||
                other.workerRatingCount == workerRatingCount) &&
            (identical(other.workerJobsCompleted, workerJobsCompleted) ||
                other.workerJobsCompleted == workerJobsCompleted) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.etaText, etaText) || other.etaText == etaText) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      jobId,
      workerId,
      workerName,
      workerPhone,
      workerPhoto,
      workerTier,
      workerRatingAvg,
      workerRatingCount,
      workerJobsCompleted,
      price,
      etaText,
      message,
      status,
      createdAt);

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OfferDtoImplCopyWith<_$OfferDtoImpl> get copyWith =>
      __$$OfferDtoImplCopyWithImpl<_$OfferDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OfferDtoImplToJson(
      this,
    );
  }
}

abstract class _OfferDto extends OfferDto {
  const factory _OfferDto(
          {required final int id,
          @JsonKey(name: 'job_id') required final int jobId,
          @JsonKey(name: 'worker_id') required final int workerId,
          @JsonKey(name: 'worker_name') final String workerName,
          @JsonKey(name: 'worker_phone') final String? workerPhone,
          @JsonKey(name: 'worker_photo') final String? workerPhoto,
          @JsonKey(name: 'worker_tier') final String workerTier,
          @JsonKey(name: 'worker_rating_avg', fromJson: _toOfferDouble)
          final double workerRatingAvg,
          @JsonKey(name: 'worker_rating_count') final int workerRatingCount,
          @JsonKey(name: 'worker_jobs_completed') final int workerJobsCompleted,
          @JsonKey(fromJson: _toOfferDouble) final double price,
          @JsonKey(name: 'eta_text') final String etaText,
          final String message,
          final String status,
          @JsonKey(name: 'created_at') required final DateTime createdAt}) =
      _$OfferDtoImpl;
  const _OfferDto._() : super._();

  factory _OfferDto.fromJson(Map<String, dynamic> json) =
      _$OfferDtoImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'job_id')
  int get jobId;
  @override
  @JsonKey(name: 'worker_id')
  int get workerId;
  @override
  @JsonKey(name: 'worker_name')
  String get workerName;
  @override
  @JsonKey(name: 'worker_phone')
  String? get workerPhone;
  @override
  @JsonKey(name: 'worker_photo')
  String? get workerPhoto;
  @override
  @JsonKey(name: 'worker_tier')
  String get workerTier;
  @override
  @JsonKey(name: 'worker_rating_avg', fromJson: _toOfferDouble)
  double get workerRatingAvg;
  @override
  @JsonKey(name: 'worker_rating_count')
  int get workerRatingCount;
  @override
  @JsonKey(name: 'worker_jobs_completed')
  int get workerJobsCompleted;
  @override
  @JsonKey(fromJson: _toOfferDouble)
  double get price;
  @override
  @JsonKey(name: 'eta_text')
  String get etaText;
  @override
  String get message;
  @override
  String get status;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of OfferDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OfferDtoImplCopyWith<_$OfferDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

MyOfferDto _$MyOfferDtoFromJson(Map<String, dynamic> json) {
  return _MyOfferDto.fromJson(json);
}

/// @nodoc
mixin _$MyOfferDto {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'job_id')
  int get jobId => throw _privateConstructorUsedError;
  @JsonKey(name: 'job_title')
  String get jobTitle => throw _privateConstructorUsedError;
  @JsonKey(name: 'job_status')
  String get jobStatus => throw _privateConstructorUsedError;
  @JsonKey(name: 'job_category')
  String get jobCategory => throw _privateConstructorUsedError;
  @JsonKey(name: 'job_area')
  String get jobArea => throw _privateConstructorUsedError;
  @JsonKey(name: 'customer_name')
  String get customerName => throw _privateConstructorUsedError;
  @JsonKey(name: 'customer_phone')
  String? get customerPhone => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _toOfferDouble)
  double get price => throw _privateConstructorUsedError;
  @JsonKey(name: 'eta_text')
  String get etaText => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this MyOfferDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MyOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MyOfferDtoCopyWith<MyOfferDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MyOfferDtoCopyWith<$Res> {
  factory $MyOfferDtoCopyWith(
          MyOfferDto value, $Res Function(MyOfferDto) then) =
      _$MyOfferDtoCopyWithImpl<$Res, MyOfferDto>;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'job_id') int jobId,
      @JsonKey(name: 'job_title') String jobTitle,
      @JsonKey(name: 'job_status') String jobStatus,
      @JsonKey(name: 'job_category') String jobCategory,
      @JsonKey(name: 'job_area') String jobArea,
      @JsonKey(name: 'customer_name') String customerName,
      @JsonKey(name: 'customer_phone') String? customerPhone,
      @JsonKey(fromJson: _toOfferDouble) double price,
      @JsonKey(name: 'eta_text') String etaText,
      String message,
      String status,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class _$MyOfferDtoCopyWithImpl<$Res, $Val extends MyOfferDto>
    implements $MyOfferDtoCopyWith<$Res> {
  _$MyOfferDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MyOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? jobTitle = null,
    Object? jobStatus = null,
    Object? jobCategory = null,
    Object? jobArea = null,
    Object? customerName = null,
    Object? customerPhone = freezed,
    Object? price = null,
    Object? etaText = null,
    Object? message = null,
    Object? status = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      jobId: null == jobId
          ? _value.jobId
          : jobId // ignore: cast_nullable_to_non_nullable
              as int,
      jobTitle: null == jobTitle
          ? _value.jobTitle
          : jobTitle // ignore: cast_nullable_to_non_nullable
              as String,
      jobStatus: null == jobStatus
          ? _value.jobStatus
          : jobStatus // ignore: cast_nullable_to_non_nullable
              as String,
      jobCategory: null == jobCategory
          ? _value.jobCategory
          : jobCategory // ignore: cast_nullable_to_non_nullable
              as String,
      jobArea: null == jobArea
          ? _value.jobArea
          : jobArea // ignore: cast_nullable_to_non_nullable
              as String,
      customerName: null == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String,
      customerPhone: freezed == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      etaText: null == etaText
          ? _value.etaText
          : etaText // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MyOfferDtoImplCopyWith<$Res>
    implements $MyOfferDtoCopyWith<$Res> {
  factory _$$MyOfferDtoImplCopyWith(
          _$MyOfferDtoImpl value, $Res Function(_$MyOfferDtoImpl) then) =
      __$$MyOfferDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'job_id') int jobId,
      @JsonKey(name: 'job_title') String jobTitle,
      @JsonKey(name: 'job_status') String jobStatus,
      @JsonKey(name: 'job_category') String jobCategory,
      @JsonKey(name: 'job_area') String jobArea,
      @JsonKey(name: 'customer_name') String customerName,
      @JsonKey(name: 'customer_phone') String? customerPhone,
      @JsonKey(fromJson: _toOfferDouble) double price,
      @JsonKey(name: 'eta_text') String etaText,
      String message,
      String status,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class __$$MyOfferDtoImplCopyWithImpl<$Res>
    extends _$MyOfferDtoCopyWithImpl<$Res, _$MyOfferDtoImpl>
    implements _$$MyOfferDtoImplCopyWith<$Res> {
  __$$MyOfferDtoImplCopyWithImpl(
      _$MyOfferDtoImpl _value, $Res Function(_$MyOfferDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of MyOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? jobId = null,
    Object? jobTitle = null,
    Object? jobStatus = null,
    Object? jobCategory = null,
    Object? jobArea = null,
    Object? customerName = null,
    Object? customerPhone = freezed,
    Object? price = null,
    Object? etaText = null,
    Object? message = null,
    Object? status = null,
    Object? createdAt = null,
  }) {
    return _then(_$MyOfferDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      jobId: null == jobId
          ? _value.jobId
          : jobId // ignore: cast_nullable_to_non_nullable
              as int,
      jobTitle: null == jobTitle
          ? _value.jobTitle
          : jobTitle // ignore: cast_nullable_to_non_nullable
              as String,
      jobStatus: null == jobStatus
          ? _value.jobStatus
          : jobStatus // ignore: cast_nullable_to_non_nullable
              as String,
      jobCategory: null == jobCategory
          ? _value.jobCategory
          : jobCategory // ignore: cast_nullable_to_non_nullable
              as String,
      jobArea: null == jobArea
          ? _value.jobArea
          : jobArea // ignore: cast_nullable_to_non_nullable
              as String,
      customerName: null == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String,
      customerPhone: freezed == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      etaText: null == etaText
          ? _value.etaText
          : etaText // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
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
class _$MyOfferDtoImpl extends _MyOfferDto {
  const _$MyOfferDtoImpl(
      {required this.id,
      @JsonKey(name: 'job_id') required this.jobId,
      @JsonKey(name: 'job_title') this.jobTitle = '',
      @JsonKey(name: 'job_status') this.jobStatus = 'posted',
      @JsonKey(name: 'job_category') this.jobCategory = '',
      @JsonKey(name: 'job_area') this.jobArea = '',
      @JsonKey(name: 'customer_name') this.customerName = '',
      @JsonKey(name: 'customer_phone') this.customerPhone,
      @JsonKey(fromJson: _toOfferDouble) this.price = 0.0,
      @JsonKey(name: 'eta_text') this.etaText = '',
      this.message = '',
      this.status = 'pending',
      @JsonKey(name: 'created_at') required this.createdAt})
      : super._();

  factory _$MyOfferDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MyOfferDtoImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'job_id')
  final int jobId;
  @override
  @JsonKey(name: 'job_title')
  final String jobTitle;
  @override
  @JsonKey(name: 'job_status')
  final String jobStatus;
  @override
  @JsonKey(name: 'job_category')
  final String jobCategory;
  @override
  @JsonKey(name: 'job_area')
  final String jobArea;
  @override
  @JsonKey(name: 'customer_name')
  final String customerName;
  @override
  @JsonKey(name: 'customer_phone')
  final String? customerPhone;
  @override
  @JsonKey(fromJson: _toOfferDouble)
  final double price;
  @override
  @JsonKey(name: 'eta_text')
  final String etaText;
  @override
  @JsonKey()
  final String message;
  @override
  @JsonKey()
  final String status;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'MyOfferDto(id: $id, jobId: $jobId, jobTitle: $jobTitle, jobStatus: $jobStatus, jobCategory: $jobCategory, jobArea: $jobArea, customerName: $customerName, customerPhone: $customerPhone, price: $price, etaText: $etaText, message: $message, status: $status, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MyOfferDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.jobId, jobId) || other.jobId == jobId) &&
            (identical(other.jobTitle, jobTitle) ||
                other.jobTitle == jobTitle) &&
            (identical(other.jobStatus, jobStatus) ||
                other.jobStatus == jobStatus) &&
            (identical(other.jobCategory, jobCategory) ||
                other.jobCategory == jobCategory) &&
            (identical(other.jobArea, jobArea) || other.jobArea == jobArea) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.customerPhone, customerPhone) ||
                other.customerPhone == customerPhone) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.etaText, etaText) || other.etaText == etaText) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      jobId,
      jobTitle,
      jobStatus,
      jobCategory,
      jobArea,
      customerName,
      customerPhone,
      price,
      etaText,
      message,
      status,
      createdAt);

  /// Create a copy of MyOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MyOfferDtoImplCopyWith<_$MyOfferDtoImpl> get copyWith =>
      __$$MyOfferDtoImplCopyWithImpl<_$MyOfferDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MyOfferDtoImplToJson(
      this,
    );
  }
}

abstract class _MyOfferDto extends MyOfferDto {
  const factory _MyOfferDto(
          {required final int id,
          @JsonKey(name: 'job_id') required final int jobId,
          @JsonKey(name: 'job_title') final String jobTitle,
          @JsonKey(name: 'job_status') final String jobStatus,
          @JsonKey(name: 'job_category') final String jobCategory,
          @JsonKey(name: 'job_area') final String jobArea,
          @JsonKey(name: 'customer_name') final String customerName,
          @JsonKey(name: 'customer_phone') final String? customerPhone,
          @JsonKey(fromJson: _toOfferDouble) final double price,
          @JsonKey(name: 'eta_text') final String etaText,
          final String message,
          final String status,
          @JsonKey(name: 'created_at') required final DateTime createdAt}) =
      _$MyOfferDtoImpl;
  const _MyOfferDto._() : super._();

  factory _MyOfferDto.fromJson(Map<String, dynamic> json) =
      _$MyOfferDtoImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'job_id')
  int get jobId;
  @override
  @JsonKey(name: 'job_title')
  String get jobTitle;
  @override
  @JsonKey(name: 'job_status')
  String get jobStatus;
  @override
  @JsonKey(name: 'job_category')
  String get jobCategory;
  @override
  @JsonKey(name: 'job_area')
  String get jobArea;
  @override
  @JsonKey(name: 'customer_name')
  String get customerName;
  @override
  @JsonKey(name: 'customer_phone')
  String? get customerPhone;
  @override
  @JsonKey(fromJson: _toOfferDouble)
  double get price;
  @override
  @JsonKey(name: 'eta_text')
  String get etaText;
  @override
  String get message;
  @override
  String get status;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of MyOfferDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MyOfferDtoImplCopyWith<_$MyOfferDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PaginatedMyOffersDto _$PaginatedMyOffersDtoFromJson(Map<String, dynamic> json) {
  return _PaginatedMyOffersDto.fromJson(json);
}

/// @nodoc
mixin _$PaginatedMyOffersDto {
  int get count => throw _privateConstructorUsedError;
  String? get next => throw _privateConstructorUsedError;
  String? get previous => throw _privateConstructorUsedError;
  List<MyOfferDto> get results => throw _privateConstructorUsedError;

  /// Serializes this PaginatedMyOffersDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PaginatedMyOffersDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PaginatedMyOffersDtoCopyWith<PaginatedMyOffersDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PaginatedMyOffersDtoCopyWith<$Res> {
  factory $PaginatedMyOffersDtoCopyWith(PaginatedMyOffersDto value,
          $Res Function(PaginatedMyOffersDto) then) =
      _$PaginatedMyOffersDtoCopyWithImpl<$Res, PaginatedMyOffersDto>;
  @useResult
  $Res call(
      {int count, String? next, String? previous, List<MyOfferDto> results});
}

/// @nodoc
class _$PaginatedMyOffersDtoCopyWithImpl<$Res,
        $Val extends PaginatedMyOffersDto>
    implements $PaginatedMyOffersDtoCopyWith<$Res> {
  _$PaginatedMyOffersDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PaginatedMyOffersDto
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
              as List<MyOfferDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PaginatedMyOffersDtoImplCopyWith<$Res>
    implements $PaginatedMyOffersDtoCopyWith<$Res> {
  factory _$$PaginatedMyOffersDtoImplCopyWith(_$PaginatedMyOffersDtoImpl value,
          $Res Function(_$PaginatedMyOffersDtoImpl) then) =
      __$$PaginatedMyOffersDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int count, String? next, String? previous, List<MyOfferDto> results});
}

/// @nodoc
class __$$PaginatedMyOffersDtoImplCopyWithImpl<$Res>
    extends _$PaginatedMyOffersDtoCopyWithImpl<$Res, _$PaginatedMyOffersDtoImpl>
    implements _$$PaginatedMyOffersDtoImplCopyWith<$Res> {
  __$$PaginatedMyOffersDtoImplCopyWithImpl(_$PaginatedMyOffersDtoImpl _value,
      $Res Function(_$PaginatedMyOffersDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of PaginatedMyOffersDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? count = null,
    Object? next = freezed,
    Object? previous = freezed,
    Object? results = null,
  }) {
    return _then(_$PaginatedMyOffersDtoImpl(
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
              as List<MyOfferDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PaginatedMyOffersDtoImpl extends _PaginatedMyOffersDto {
  const _$PaginatedMyOffersDtoImpl(
      {required this.count,
      this.next,
      this.previous,
      final List<MyOfferDto> results = const []})
      : _results = results,
        super._();

  factory _$PaginatedMyOffersDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$PaginatedMyOffersDtoImplFromJson(json);

  @override
  final int count;
  @override
  final String? next;
  @override
  final String? previous;
  final List<MyOfferDto> _results;
  @override
  @JsonKey()
  List<MyOfferDto> get results {
    if (_results is EqualUnmodifiableListView) return _results;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_results);
  }

  @override
  String toString() {
    return 'PaginatedMyOffersDto(count: $count, next: $next, previous: $previous, results: $results)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PaginatedMyOffersDtoImpl &&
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

  /// Create a copy of PaginatedMyOffersDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PaginatedMyOffersDtoImplCopyWith<_$PaginatedMyOffersDtoImpl>
      get copyWith =>
          __$$PaginatedMyOffersDtoImplCopyWithImpl<_$PaginatedMyOffersDtoImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PaginatedMyOffersDtoImplToJson(
      this,
    );
  }
}

abstract class _PaginatedMyOffersDto extends PaginatedMyOffersDto {
  const factory _PaginatedMyOffersDto(
      {required final int count,
      final String? next,
      final String? previous,
      final List<MyOfferDto> results}) = _$PaginatedMyOffersDtoImpl;
  const _PaginatedMyOffersDto._() : super._();

  factory _PaginatedMyOffersDto.fromJson(Map<String, dynamic> json) =
      _$PaginatedMyOffersDtoImpl.fromJson;

  @override
  int get count;
  @override
  String? get next;
  @override
  String? get previous;
  @override
  List<MyOfferDto> get results;

  /// Create a copy of PaginatedMyOffersDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PaginatedMyOffersDtoImplCopyWith<_$PaginatedMyOffersDtoImpl>
      get copyWith => throw _privateConstructorUsedError;
}
