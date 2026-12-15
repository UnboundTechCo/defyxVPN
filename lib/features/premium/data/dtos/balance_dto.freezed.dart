// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'balance_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BalanceResponse {

@JsonKey(name: 'balance') double get balance;
/// Create a copy of BalanceResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BalanceResponseCopyWith<BalanceResponse> get copyWith => _$BalanceResponseCopyWithImpl<BalanceResponse>(this as BalanceResponse, _$identity);

  /// Serializes this BalanceResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BalanceResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BalanceResponse&&(identical(other.balance, _this.balance) || other.balance == _this.balance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BalanceResponse;
  return Object.hash(runtimeType,_this.balance);
}

@override
String toString() {
  final _this = this as BalanceResponse;
  return 'BalanceResponse(balance: ${_this.balance})';
}


}

/// @nodoc
abstract mixin class $BalanceResponseCopyWith<$Res>  {
  factory $BalanceResponseCopyWith(BalanceResponse value, $Res Function(BalanceResponse) _then) = _$BalanceResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'balance') double balance
});




}
/// @nodoc
class _$BalanceResponseCopyWithImpl<$Res>
    implements $BalanceResponseCopyWith<$Res> {
  _$BalanceResponseCopyWithImpl(this._self, this._then);

  final BalanceResponse _self;
  final $Res Function(BalanceResponse) _then;

/// Create a copy of BalanceResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? balance = null,}) {
  return _then(BalanceResponse(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [BalanceResponse].
extension BalanceResponsePatterns on BalanceResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BalanceResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BalanceResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BalanceResponse value)  $default,){
final _that = this;
switch (_that) {
case _BalanceResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BalanceResponse value)?  $default,){
final _that = this;
switch (_that) {
case _BalanceResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'balance')  double balance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BalanceResponse() when $default != null:
return $default(_that.balance);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'balance')  double balance)  $default,) {final _that = this;
switch (_that) {
case _BalanceResponse():
return $default(_that.balance);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'balance')  double balance)?  $default,) {final _that = this;
switch (_that) {
case _BalanceResponse() when $default != null:
return $default(_that.balance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BalanceResponse implements BalanceResponse {
  const _BalanceResponse({@JsonKey(name: 'balance') required this.balance});
  factory _BalanceResponse.fromJson(Map<String, dynamic> json) => _$BalanceResponseFromJson(json);

@override@JsonKey(name: 'balance') final  double balance;

/// Create a copy of BalanceResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BalanceResponseCopyWith<_BalanceResponse> get copyWith => __$BalanceResponseCopyWithImpl<_BalanceResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BalanceResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BalanceResponse&&(identical(other.balance, balance) || other.balance == balance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,balance);
}

@override
String toString() {
    return 'BalanceResponse(balance: $balance)';
}


}

/// @nodoc
abstract mixin class _$BalanceResponseCopyWith<$Res> implements $BalanceResponseCopyWith<$Res> {
  factory _$BalanceResponseCopyWith(_BalanceResponse value, $Res Function(_BalanceResponse) _then) = __$BalanceResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'balance') double balance
});




}
/// @nodoc
class __$BalanceResponseCopyWithImpl<$Res>
    implements _$BalanceResponseCopyWith<$Res> {
  __$BalanceResponseCopyWithImpl(this._self, this._then);

  final _BalanceResponse _self;
  final $Res Function(_BalanceResponse) _then;

/// Create a copy of BalanceResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? balance = null,}) {
  return _then(_BalanceResponse(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
