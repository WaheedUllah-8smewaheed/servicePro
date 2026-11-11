// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallet_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WalletTransactionDto _$WalletTransactionDtoFromJson(Map<String, dynamic> json) {
  return _WalletTransactionDto.fromJson(json);
}

/// @nodoc
mixin _$WalletTransactionDto {
  int get id => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  @JsonKey(name: 'type_display')
  String get typeDisplay => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _toWalletDouble)
  double get amount => throw _privateConstructorUsedError;
  @JsonKey(name: 'balance_after', fromJson: _toWalletDouble)
  double get balanceAfter => throw _privateConstructorUsedError;
  String get reference => throw _privateConstructorUsedError;
  String get note => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this WalletTransactionDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WalletTransactionDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WalletTransactionDtoCopyWith<WalletTransactionDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WalletTransactionDtoCopyWith<$Res> {
  factory $WalletTransactionDtoCopyWith(WalletTransactionDto value,
          $Res Function(WalletTransactionDto) then) =
      _$WalletTransactionDtoCopyWithImpl<$Res, WalletTransactionDto>;
  @useResult
  $Res call(
      {int id,
      String type,
      @JsonKey(name: 'type_display') String typeDisplay,
      @JsonKey(fromJson: _toWalletDouble) double amount,
      @JsonKey(name: 'balance_after', fromJson: _toWalletDouble)
      double balanceAfter,
      String reference,
      String note,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class _$WalletTransactionDtoCopyWithImpl<$Res,
        $Val extends WalletTransactionDto>
    implements $WalletTransactionDtoCopyWith<$Res> {
  _$WalletTransactionDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WalletTransactionDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? typeDisplay = null,
    Object? amount = null,
    Object? balanceAfter = null,
    Object? reference = null,
    Object? note = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      typeDisplay: null == typeDisplay
          ? _value.typeDisplay
          : typeDisplay // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      balanceAfter: null == balanceAfter
          ? _value.balanceAfter
          : balanceAfter // ignore: cast_nullable_to_non_nullable
              as double,
      reference: null == reference
          ? _value.reference
          : reference // ignore: cast_nullable_to_non_nullable
              as String,
      note: null == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WalletTransactionDtoImplCopyWith<$Res>
    implements $WalletTransactionDtoCopyWith<$Res> {
  factory _$$WalletTransactionDtoImplCopyWith(_$WalletTransactionDtoImpl value,
          $Res Function(_$WalletTransactionDtoImpl) then) =
      __$$WalletTransactionDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String type,
      @JsonKey(name: 'type_display') String typeDisplay,
      @JsonKey(fromJson: _toWalletDouble) double amount,
      @JsonKey(name: 'balance_after', fromJson: _toWalletDouble)
      double balanceAfter,
      String reference,
      String note,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class __$$WalletTransactionDtoImplCopyWithImpl<$Res>
    extends _$WalletTransactionDtoCopyWithImpl<$Res, _$WalletTransactionDtoImpl>
    implements _$$WalletTransactionDtoImplCopyWith<$Res> {
  __$$WalletTransactionDtoImplCopyWithImpl(_$WalletTransactionDtoImpl _value,
      $Res Function(_$WalletTransactionDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of WalletTransactionDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? typeDisplay = null,
    Object? amount = null,
    Object? balanceAfter = null,
    Object? reference = null,
    Object? note = null,
    Object? createdAt = null,
  }) {
    return _then(_$WalletTransactionDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      typeDisplay: null == typeDisplay
          ? _value.typeDisplay
          : typeDisplay // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      balanceAfter: null == balanceAfter
          ? _value.balanceAfter
          : balanceAfter // ignore: cast_nullable_to_non_nullable
              as double,
      reference: null == reference
          ? _value.reference
          : reference // ignore: cast_nullable_to_non_nullable
              as String,
      note: null == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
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
class _$WalletTransactionDtoImpl extends _WalletTransactionDto {
  const _$WalletTransactionDtoImpl(
      {required this.id,
      required this.type,
      @JsonKey(name: 'type_display') this.typeDisplay = '',
      @JsonKey(fromJson: _toWalletDouble) this.amount = 0.0,
      @JsonKey(name: 'balance_after', fromJson: _toWalletDouble)
      this.balanceAfter = 0.0,
      this.reference = '',
      this.note = '',
      @JsonKey(name: 'created_at') required this.createdAt})
      : super._();

  factory _$WalletTransactionDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$WalletTransactionDtoImplFromJson(json);

  @override
  final int id;
  @override
  final String type;
  @override
  @JsonKey(name: 'type_display')
  final String typeDisplay;
  @override
  @JsonKey(fromJson: _toWalletDouble)
  final double amount;
  @override
  @JsonKey(name: 'balance_after', fromJson: _toWalletDouble)
  final double balanceAfter;
  @override
  @JsonKey()
  final String reference;
  @override
  @JsonKey()
  final String note;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'WalletTransactionDto(id: $id, type: $type, typeDisplay: $typeDisplay, amount: $amount, balanceAfter: $balanceAfter, reference: $reference, note: $note, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WalletTransactionDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.typeDisplay, typeDisplay) ||
                other.typeDisplay == typeDisplay) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.balanceAfter, balanceAfter) ||
                other.balanceAfter == balanceAfter) &&
            (identical(other.reference, reference) ||
                other.reference == reference) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, type, typeDisplay, amount,
      balanceAfter, reference, note, createdAt);

  /// Create a copy of WalletTransactionDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WalletTransactionDtoImplCopyWith<_$WalletTransactionDtoImpl>
      get copyWith =>
          __$$WalletTransactionDtoImplCopyWithImpl<_$WalletTransactionDtoImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WalletTransactionDtoImplToJson(
      this,
    );
  }
}

abstract class _WalletTransactionDto extends WalletTransactionDto {
  const factory _WalletTransactionDto(
          {required final int id,
          required final String type,
          @JsonKey(name: 'type_display') final String typeDisplay,
          @JsonKey(fromJson: _toWalletDouble) final double amount,
          @JsonKey(name: 'balance_after', fromJson: _toWalletDouble)
          final double balanceAfter,
          final String reference,
          final String note,
          @JsonKey(name: 'created_at') required final DateTime createdAt}) =
      _$WalletTransactionDtoImpl;
  const _WalletTransactionDto._() : super._();

  factory _WalletTransactionDto.fromJson(Map<String, dynamic> json) =
      _$WalletTransactionDtoImpl.fromJson;

  @override
  int get id;
  @override
  String get type;
  @override
  @JsonKey(name: 'type_display')
  String get typeDisplay;
  @override
  @JsonKey(fromJson: _toWalletDouble)
  double get amount;
  @override
  @JsonKey(name: 'balance_after', fromJson: _toWalletDouble)
  double get balanceAfter;
  @override
  String get reference;
  @override
  String get note;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of WalletTransactionDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WalletTransactionDtoImplCopyWith<_$WalletTransactionDtoImpl>
      get copyWith => throw _privateConstructorUsedError;
}

WalletDto _$WalletDtoFromJson(Map<String, dynamic> json) {
  return _WalletDto.fromJson(json);
}

/// @nodoc
mixin _$WalletDto {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_name')
  String get workerName => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _toWalletDouble)
  double get balance => throw _privateConstructorUsedError;
  List<WalletTransactionDto> get transactions =>
      throw _privateConstructorUsedError;

  /// Serializes this WalletDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WalletDtoCopyWith<WalletDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WalletDtoCopyWith<$Res> {
  factory $WalletDtoCopyWith(WalletDto value, $Res Function(WalletDto) then) =
      _$WalletDtoCopyWithImpl<$Res, WalletDto>;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'worker_name') String workerName,
      @JsonKey(fromJson: _toWalletDouble) double balance,
      List<WalletTransactionDto> transactions});
}

/// @nodoc
class _$WalletDtoCopyWithImpl<$Res, $Val extends WalletDto>
    implements $WalletDtoCopyWith<$Res> {
  _$WalletDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? workerName = null,
    Object? balance = null,
    Object? transactions = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      workerName: null == workerName
          ? _value.workerName
          : workerName // ignore: cast_nullable_to_non_nullable
              as String,
      balance: null == balance
          ? _value.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as double,
      transactions: null == transactions
          ? _value.transactions
          : transactions // ignore: cast_nullable_to_non_nullable
              as List<WalletTransactionDto>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WalletDtoImplCopyWith<$Res>
    implements $WalletDtoCopyWith<$Res> {
  factory _$$WalletDtoImplCopyWith(
          _$WalletDtoImpl value, $Res Function(_$WalletDtoImpl) then) =
      __$$WalletDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'worker_name') String workerName,
      @JsonKey(fromJson: _toWalletDouble) double balance,
      List<WalletTransactionDto> transactions});
}

/// @nodoc
class __$$WalletDtoImplCopyWithImpl<$Res>
    extends _$WalletDtoCopyWithImpl<$Res, _$WalletDtoImpl>
    implements _$$WalletDtoImplCopyWith<$Res> {
  __$$WalletDtoImplCopyWithImpl(
      _$WalletDtoImpl _value, $Res Function(_$WalletDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? workerName = null,
    Object? balance = null,
    Object? transactions = null,
  }) {
    return _then(_$WalletDtoImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      workerName: null == workerName
          ? _value.workerName
          : workerName // ignore: cast_nullable_to_non_nullable
              as String,
      balance: null == balance
          ? _value.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as double,
      transactions: null == transactions
          ? _value._transactions
          : transactions // ignore: cast_nullable_to_non_nullable
              as List<WalletTransactionDto>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WalletDtoImpl extends _WalletDto {
  const _$WalletDtoImpl(
      {required this.id,
      @JsonKey(name: 'worker_name') this.workerName = '',
      @JsonKey(fromJson: _toWalletDouble) this.balance = 0.0,
      final List<WalletTransactionDto> transactions = const []})
      : _transactions = transactions,
        super._();

  factory _$WalletDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$WalletDtoImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'worker_name')
  final String workerName;
  @override
  @JsonKey(fromJson: _toWalletDouble)
  final double balance;
  final List<WalletTransactionDto> _transactions;
  @override
  @JsonKey()
  List<WalletTransactionDto> get transactions {
    if (_transactions is EqualUnmodifiableListView) return _transactions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_transactions);
  }

  @override
  String toString() {
    return 'WalletDto(id: $id, workerName: $workerName, balance: $balance, transactions: $transactions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WalletDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.workerName, workerName) ||
                other.workerName == workerName) &&
            (identical(other.balance, balance) || other.balance == balance) &&
            const DeepCollectionEquality()
                .equals(other._transactions, _transactions));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, workerName, balance,
      const DeepCollectionEquality().hash(_transactions));

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WalletDtoImplCopyWith<_$WalletDtoImpl> get copyWith =>
      __$$WalletDtoImplCopyWithImpl<_$WalletDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WalletDtoImplToJson(
      this,
    );
  }
}

abstract class _WalletDto extends WalletDto {
  const factory _WalletDto(
      {required final int id,
      @JsonKey(name: 'worker_name') final String workerName,
      @JsonKey(fromJson: _toWalletDouble) final double balance,
      final List<WalletTransactionDto> transactions}) = _$WalletDtoImpl;
  const _WalletDto._() : super._();

  factory _WalletDto.fromJson(Map<String, dynamic> json) =
      _$WalletDtoImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'worker_name')
  String get workerName;
  @override
  @JsonKey(fromJson: _toWalletDouble)
  double get balance;
  @override
  List<WalletTransactionDto> get transactions;

  /// Create a copy of WalletDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WalletDtoImplCopyWith<_$WalletDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
