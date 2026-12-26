// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_pricing_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeviceOption {

@JsonKey(name: 'devices') int get devices;@JsonKey(name: 'data_volume_gb') double get dataVolumeGb;@JsonKey(name: 'price') double get price;@JsonKey(name: 'international_price') double get internationalPrice;
/// Create a copy of DeviceOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceOptionCopyWith<DeviceOption> get copyWith => _$DeviceOptionCopyWithImpl<DeviceOption>(this as DeviceOption, _$identity);

  /// Serializes this DeviceOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeviceOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceOption&&(identical(other.devices, _this.devices) || other.devices == _this.devices)&&(identical(other.dataVolumeGb, _this.dataVolumeGb) || other.dataVolumeGb == _this.dataVolumeGb)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.internationalPrice, _this.internationalPrice) || other.internationalPrice == _this.internationalPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeviceOption;
  return Object.hash(runtimeType,_this.devices,_this.dataVolumeGb,_this.price,_this.internationalPrice);
}

@override
String toString() {
  final _this = this as DeviceOption;
  return 'DeviceOption(devices: ${_this.devices}, dataVolumeGb: ${_this.dataVolumeGb}, price: ${_this.price}, internationalPrice: ${_this.internationalPrice})';
}


}

/// @nodoc
abstract mixin class $DeviceOptionCopyWith<$Res>  {
  factory $DeviceOptionCopyWith(DeviceOption value, $Res Function(DeviceOption) _then) = _$DeviceOptionCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'devices') int devices,@JsonKey(name: 'data_volume_gb') double dataVolumeGb,@JsonKey(name: 'price') double price,@JsonKey(name: 'international_price') double internationalPrice
});




}
/// @nodoc
class _$DeviceOptionCopyWithImpl<$Res>
    implements $DeviceOptionCopyWith<$Res> {
  _$DeviceOptionCopyWithImpl(this._self, this._then);

  final DeviceOption _self;
  final $Res Function(DeviceOption) _then;

/// Create a copy of DeviceOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? devices = null,Object? dataVolumeGb = null,Object? price = null,Object? internationalPrice = null,}) {
  return _then(DeviceOption(
devices: null == devices ? _self.devices : devices // ignore: cast_nullable_to_non_nullable
as int,dataVolumeGb: null == dataVolumeGb ? _self.dataVolumeGb : dataVolumeGb // ignore: cast_nullable_to_non_nullable
as double,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,internationalPrice: null == internationalPrice ? _self.internationalPrice : internationalPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceOption].
extension DeviceOptionPatterns on DeviceOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceOption value)  $default,){
final _that = this;
switch (_that) {
case _DeviceOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceOption value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'devices')  int devices, @JsonKey(name: 'data_volume_gb')  double dataVolumeGb, @JsonKey(name: 'price')  double price, @JsonKey(name: 'international_price')  double internationalPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceOption() when $default != null:
return $default(_that.devices,_that.dataVolumeGb,_that.price,_that.internationalPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'devices')  int devices, @JsonKey(name: 'data_volume_gb')  double dataVolumeGb, @JsonKey(name: 'price')  double price, @JsonKey(name: 'international_price')  double internationalPrice)  $default,) {final _that = this;
switch (_that) {
case _DeviceOption():
return $default(_that.devices,_that.dataVolumeGb,_that.price,_that.internationalPrice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'devices')  int devices, @JsonKey(name: 'data_volume_gb')  double dataVolumeGb, @JsonKey(name: 'price')  double price, @JsonKey(name: 'international_price')  double internationalPrice)?  $default,) {final _that = this;
switch (_that) {
case _DeviceOption() when $default != null:
return $default(_that.devices,_that.dataVolumeGb,_that.price,_that.internationalPrice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceOption implements DeviceOption {
  const _DeviceOption({@JsonKey(name: 'devices') required this.devices, @JsonKey(name: 'data_volume_gb') required this.dataVolumeGb, @JsonKey(name: 'price') required this.price, @JsonKey(name: 'international_price') required this.internationalPrice});
  factory _DeviceOption.fromJson(Map<String, dynamic> json) => _$DeviceOptionFromJson(json);

@override@JsonKey(name: 'devices') final  int devices;
@override@JsonKey(name: 'data_volume_gb') final  double dataVolumeGb;
@override@JsonKey(name: 'price') final  double price;
@override@JsonKey(name: 'international_price') final  double internationalPrice;

/// Create a copy of DeviceOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceOptionCopyWith<_DeviceOption> get copyWith => __$DeviceOptionCopyWithImpl<_DeviceOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceOption&&(identical(other.devices, devices) || other.devices == devices)&&(identical(other.dataVolumeGb, dataVolumeGb) || other.dataVolumeGb == dataVolumeGb)&&(identical(other.price, price) || other.price == price)&&(identical(other.internationalPrice, internationalPrice) || other.internationalPrice == internationalPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,devices,dataVolumeGb,price,internationalPrice);
}

@override
String toString() {
    return 'DeviceOption(devices: $devices, dataVolumeGb: $dataVolumeGb, price: $price, internationalPrice: $internationalPrice)';
}


}

/// @nodoc
abstract mixin class _$DeviceOptionCopyWith<$Res> implements $DeviceOptionCopyWith<$Res> {
  factory _$DeviceOptionCopyWith(_DeviceOption value, $Res Function(_DeviceOption) _then) = __$DeviceOptionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'devices') int devices,@JsonKey(name: 'data_volume_gb') double dataVolumeGb,@JsonKey(name: 'price') double price,@JsonKey(name: 'international_price') double internationalPrice
});




}
/// @nodoc
class __$DeviceOptionCopyWithImpl<$Res>
    implements _$DeviceOptionCopyWith<$Res> {
  __$DeviceOptionCopyWithImpl(this._self, this._then);

  final _DeviceOption _self;
  final $Res Function(_DeviceOption) _then;

/// Create a copy of DeviceOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? devices = null,Object? dataVolumeGb = null,Object? price = null,Object? internationalPrice = null,}) {
  return _then(_DeviceOption(
devices: null == devices ? _self.devices : devices // ignore: cast_nullable_to_non_nullable
as int,dataVolumeGb: null == dataVolumeGb ? _self.dataVolumeGb : dataVolumeGb // ignore: cast_nullable_to_non_nullable
as double,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,internationalPrice: null == internationalPrice ? _self.internationalPrice : internationalPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$DevicePricing {

@JsonKey(name: 'options') List<DeviceOption> get options;
/// Create a copy of DevicePricing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevicePricingCopyWith<DevicePricing> get copyWith => _$DevicePricingCopyWithImpl<DevicePricing>(this as DevicePricing, _$identity);

  /// Serializes this DevicePricing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DevicePricing;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevicePricing&&const DeepCollectionEquality().equals(other.options, _this.options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DevicePricing;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.options));
}

@override
String toString() {
  final _this = this as DevicePricing;
  return 'DevicePricing(options: ${_this.options})';
}


}

/// @nodoc
abstract mixin class $DevicePricingCopyWith<$Res>  {
  factory $DevicePricingCopyWith(DevicePricing value, $Res Function(DevicePricing) _then) = _$DevicePricingCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'options') List<DeviceOption> options
});




}
/// @nodoc
class _$DevicePricingCopyWithImpl<$Res>
    implements $DevicePricingCopyWith<$Res> {
  _$DevicePricingCopyWithImpl(this._self, this._then);

  final DevicePricing _self;
  final $Res Function(DevicePricing) _then;

/// Create a copy of DevicePricing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? options = null,}) {
  return _then(DevicePricing(
options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<DeviceOption>,
  ));
}

}


/// Adds pattern-matching-related methods to [DevicePricing].
extension DevicePricingPatterns on DevicePricing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DevicePricing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DevicePricing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DevicePricing value)  $default,){
final _that = this;
switch (_that) {
case _DevicePricing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DevicePricing value)?  $default,){
final _that = this;
switch (_that) {
case _DevicePricing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'options')  List<DeviceOption> options)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DevicePricing() when $default != null:
return $default(_that.options);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'options')  List<DeviceOption> options)  $default,) {final _that = this;
switch (_that) {
case _DevicePricing():
return $default(_that.options);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'options')  List<DeviceOption> options)?  $default,) {final _that = this;
switch (_that) {
case _DevicePricing() when $default != null:
return $default(_that.options);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DevicePricing implements DevicePricing {
  const _DevicePricing({@JsonKey(name: 'options') required  List<DeviceOption> options}): _options = options;
  factory _DevicePricing.fromJson(Map<String, dynamic> json) => _$DevicePricingFromJson(json);

 final  List<DeviceOption> _options;
@override@JsonKey(name: 'options') List<DeviceOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}


/// Create a copy of DevicePricing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DevicePricingCopyWith<_DevicePricing> get copyWith => __$DevicePricingCopyWithImpl<_DevicePricing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DevicePricingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DevicePricing&&const DeepCollectionEquality().equals(other.options, _options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_options));
}

@override
String toString() {
    return 'DevicePricing(options: $options)';
}


}

/// @nodoc
abstract mixin class _$DevicePricingCopyWith<$Res> implements $DevicePricingCopyWith<$Res> {
  factory _$DevicePricingCopyWith(_DevicePricing value, $Res Function(_DevicePricing) _then) = __$DevicePricingCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'options') List<DeviceOption> options
});




}
/// @nodoc
class __$DevicePricingCopyWithImpl<$Res>
    implements _$DevicePricingCopyWith<$Res> {
  __$DevicePricingCopyWithImpl(this._self, this._then);

  final _DevicePricing _self;
  final $Res Function(_DevicePricing) _then;

/// Create a copy of DevicePricing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? options = null,}) {
  return _then(_DevicePricing(
options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<DeviceOption>,
  ));
}


}

// dart format on
