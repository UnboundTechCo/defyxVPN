// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plans_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlansResponse {

@JsonKey(name: "id") int get id;@JsonKey(name: "name") String get name;@JsonKey(name: "description") String get description;@JsonKey(name: "duration_days") int get durationDays;@JsonKey(name: "bandwidth_limit") int get bandwidthLimit;@JsonKey(name: "price") double get price;@JsonKey(name: "international_price_multiplier") double get internationalPriceMultiplier;/// Set when the buyer picks how many devices the plan is for.
@JsonKey(name: "device_pricing", fromJson: DevicePricing.tryFromJson, includeIfNull: false) DevicePricing? get devicePricing;
/// Create a copy of PlansResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlansResponseCopyWith<PlansResponse> get copyWith => _$PlansResponseCopyWithImpl<PlansResponse>(this as PlansResponse, _$identity);

  /// Serializes this PlansResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlansResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlansResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.durationDays, _this.durationDays) || other.durationDays == _this.durationDays)&&(identical(other.bandwidthLimit, _this.bandwidthLimit) || other.bandwidthLimit == _this.bandwidthLimit)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.internationalPriceMultiplier, _this.internationalPriceMultiplier) || other.internationalPriceMultiplier == _this.internationalPriceMultiplier)&&(identical(other.devicePricing, _this.devicePricing) || other.devicePricing == _this.devicePricing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlansResponse;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.durationDays,_this.bandwidthLimit,_this.price,_this.internationalPriceMultiplier,_this.devicePricing);
}

@override
String toString() {
  final _this = this as PlansResponse;
  return 'PlansResponse(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, durationDays: ${_this.durationDays}, bandwidthLimit: ${_this.bandwidthLimit}, price: ${_this.price}, internationalPriceMultiplier: ${_this.internationalPriceMultiplier}, devicePricing: ${_this.devicePricing})';
}


}

/// @nodoc
abstract mixin class $PlansResponseCopyWith<$Res>  {
  factory $PlansResponseCopyWith(PlansResponse value, $Res Function(PlansResponse) _then) = _$PlansResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "id") int id,@JsonKey(name: "name") String name,@JsonKey(name: "description") String description,@JsonKey(name: "duration_days") int durationDays,@JsonKey(name: "bandwidth_limit") int bandwidthLimit,@JsonKey(name: "price") double price,@JsonKey(name: "international_price_multiplier") double internationalPriceMultiplier,@JsonKey(name: "device_pricing", fromJson: DevicePricing.tryFromJson, includeIfNull: false) DevicePricing? devicePricing
});


$DevicePricingCopyWith<$Res>? get devicePricing;

}
/// @nodoc
class _$PlansResponseCopyWithImpl<$Res>
    implements $PlansResponseCopyWith<$Res> {
  _$PlansResponseCopyWithImpl(this._self, this._then);

  final PlansResponse _self;
  final $Res Function(PlansResponse) _then;

/// Create a copy of PlansResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? durationDays = null,Object? bandwidthLimit = null,Object? price = null,Object? internationalPriceMultiplier = null,Object? devicePricing = freezed,}) {
  return _then(PlansResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,durationDays: null == durationDays ? _self.durationDays : durationDays // ignore: cast_nullable_to_non_nullable
as int,bandwidthLimit: null == bandwidthLimit ? _self.bandwidthLimit : bandwidthLimit // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,internationalPriceMultiplier: null == internationalPriceMultiplier ? _self.internationalPriceMultiplier : internationalPriceMultiplier // ignore: cast_nullable_to_non_nullable
as double,devicePricing: freezed == devicePricing ? _self.devicePricing : devicePricing // ignore: cast_nullable_to_non_nullable
as DevicePricing?,
  ));
}
/// Create a copy of PlansResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DevicePricingCopyWith<$Res>? get devicePricing {
    if (_self.devicePricing == null) {
    return null;
  }

  return $DevicePricingCopyWith<$Res>(_self.devicePricing!, (value) {
    return _then(_self.copyWith(devicePricing: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlansResponse].
extension PlansResponsePatterns on PlansResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlansResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlansResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlansResponse value)  $default,){
final _that = this;
switch (_that) {
case _PlansResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlansResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PlansResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "id")  int id, @JsonKey(name: "name")  String name, @JsonKey(name: "description")  String description, @JsonKey(name: "duration_days")  int durationDays, @JsonKey(name: "bandwidth_limit")  int bandwidthLimit, @JsonKey(name: "price")  double price, @JsonKey(name: "international_price_multiplier")  double internationalPriceMultiplier, @JsonKey(name: "device_pricing", fromJson: DevicePricing.tryFromJson, includeIfNull: false)  DevicePricing? devicePricing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlansResponse() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.durationDays,_that.bandwidthLimit,_that.price,_that.internationalPriceMultiplier,_that.devicePricing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "id")  int id, @JsonKey(name: "name")  String name, @JsonKey(name: "description")  String description, @JsonKey(name: "duration_days")  int durationDays, @JsonKey(name: "bandwidth_limit")  int bandwidthLimit, @JsonKey(name: "price")  double price, @JsonKey(name: "international_price_multiplier")  double internationalPriceMultiplier, @JsonKey(name: "device_pricing", fromJson: DevicePricing.tryFromJson, includeIfNull: false)  DevicePricing? devicePricing)  $default,) {final _that = this;
switch (_that) {
case _PlansResponse():
return $default(_that.id,_that.name,_that.description,_that.durationDays,_that.bandwidthLimit,_that.price,_that.internationalPriceMultiplier,_that.devicePricing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "id")  int id, @JsonKey(name: "name")  String name, @JsonKey(name: "description")  String description, @JsonKey(name: "duration_days")  int durationDays, @JsonKey(name: "bandwidth_limit")  int bandwidthLimit, @JsonKey(name: "price")  double price, @JsonKey(name: "international_price_multiplier")  double internationalPriceMultiplier, @JsonKey(name: "device_pricing", fromJson: DevicePricing.tryFromJson, includeIfNull: false)  DevicePricing? devicePricing)?  $default,) {final _that = this;
switch (_that) {
case _PlansResponse() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.durationDays,_that.bandwidthLimit,_that.price,_that.internationalPriceMultiplier,_that.devicePricing);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlansResponse implements PlansResponse {
  const _PlansResponse({@JsonKey(name: "id") required this.id, @JsonKey(name: "name") required this.name, @JsonKey(name: "description") required this.description, @JsonKey(name: "duration_days") required this.durationDays, @JsonKey(name: "bandwidth_limit") required this.bandwidthLimit, @JsonKey(name: "price") required this.price, @JsonKey(name: "international_price_multiplier") required this.internationalPriceMultiplier, @JsonKey(name: "device_pricing", fromJson: DevicePricing.tryFromJson, includeIfNull: false) this.devicePricing});
  factory _PlansResponse.fromJson(Map<String, dynamic> json) => _$PlansResponseFromJson(json);

@override@JsonKey(name: "id") final  int id;
@override@JsonKey(name: "name") final  String name;
@override@JsonKey(name: "description") final  String description;
@override@JsonKey(name: "duration_days") final  int durationDays;
@override@JsonKey(name: "bandwidth_limit") final  int bandwidthLimit;
@override@JsonKey(name: "price") final  double price;
@override@JsonKey(name: "international_price_multiplier") final  double internationalPriceMultiplier;
/// Set when the buyer picks how many devices the plan is for.
@override@JsonKey(name: "device_pricing", fromJson: DevicePricing.tryFromJson, includeIfNull: false) final  DevicePricing? devicePricing;

/// Create a copy of PlansResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlansResponseCopyWith<_PlansResponse> get copyWith => __$PlansResponseCopyWithImpl<_PlansResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlansResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlansResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.durationDays, durationDays) || other.durationDays == durationDays)&&(identical(other.bandwidthLimit, bandwidthLimit) || other.bandwidthLimit == bandwidthLimit)&&(identical(other.price, price) || other.price == price)&&(identical(other.internationalPriceMultiplier, internationalPriceMultiplier) || other.internationalPriceMultiplier == internationalPriceMultiplier)&&(identical(other.devicePricing, devicePricing) || other.devicePricing == devicePricing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,durationDays,bandwidthLimit,price,internationalPriceMultiplier,devicePricing);
}

@override
String toString() {
    return 'PlansResponse(id: $id, name: $name, description: $description, durationDays: $durationDays, bandwidthLimit: $bandwidthLimit, price: $price, internationalPriceMultiplier: $internationalPriceMultiplier, devicePricing: $devicePricing)';
}


}

/// @nodoc
abstract mixin class _$PlansResponseCopyWith<$Res> implements $PlansResponseCopyWith<$Res> {
  factory _$PlansResponseCopyWith(_PlansResponse value, $Res Function(_PlansResponse) _then) = __$PlansResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "id") int id,@JsonKey(name: "name") String name,@JsonKey(name: "description") String description,@JsonKey(name: "duration_days") int durationDays,@JsonKey(name: "bandwidth_limit") int bandwidthLimit,@JsonKey(name: "price") double price,@JsonKey(name: "international_price_multiplier") double internationalPriceMultiplier,@JsonKey(name: "device_pricing", fromJson: DevicePricing.tryFromJson, includeIfNull: false) DevicePricing? devicePricing
});


@override $DevicePricingCopyWith<$Res>? get devicePricing;

}
/// @nodoc
class __$PlansResponseCopyWithImpl<$Res>
    implements _$PlansResponseCopyWith<$Res> {
  __$PlansResponseCopyWithImpl(this._self, this._then);

  final _PlansResponse _self;
  final $Res Function(_PlansResponse) _then;

/// Create a copy of PlansResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? durationDays = null,Object? bandwidthLimit = null,Object? price = null,Object? internationalPriceMultiplier = null,Object? devicePricing = freezed,}) {
  return _then(_PlansResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,durationDays: null == durationDays ? _self.durationDays : durationDays // ignore: cast_nullable_to_non_nullable
as int,bandwidthLimit: null == bandwidthLimit ? _self.bandwidthLimit : bandwidthLimit // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,internationalPriceMultiplier: null == internationalPriceMultiplier ? _self.internationalPriceMultiplier : internationalPriceMultiplier // ignore: cast_nullable_to_non_nullable
as double,devicePricing: freezed == devicePricing ? _self.devicePricing : devicePricing // ignore: cast_nullable_to_non_nullable
as DevicePricing?,
  ));
}

/// Create a copy of PlansResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DevicePricingCopyWith<$Res>? get devicePricing {
    if (_self.devicePricing == null) {
    return null;
  }

  return $DevicePricingCopyWith<$Res>(_self.devicePricing!, (value) {
    return _then(_self.copyWith(devicePricing: value));
  });
}
}


/// @nodoc
mixin _$PlansListResponse {

@JsonKey(name: "configs") List<PlansResponse> get configs;
/// Create a copy of PlansListResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlansListResponseCopyWith<PlansListResponse> get copyWith => _$PlansListResponseCopyWithImpl<PlansListResponse>(this as PlansListResponse, _$identity);

  /// Serializes this PlansListResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlansListResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlansListResponse&&const DeepCollectionEquality().equals(other.configs, _this.configs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlansListResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.configs));
}

@override
String toString() {
  final _this = this as PlansListResponse;
  return 'PlansListResponse(configs: ${_this.configs})';
}


}

/// @nodoc
abstract mixin class $PlansListResponseCopyWith<$Res>  {
  factory $PlansListResponseCopyWith(PlansListResponse value, $Res Function(PlansListResponse) _then) = _$PlansListResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "configs") List<PlansResponse> configs
});




}
/// @nodoc
class _$PlansListResponseCopyWithImpl<$Res>
    implements $PlansListResponseCopyWith<$Res> {
  _$PlansListResponseCopyWithImpl(this._self, this._then);

  final PlansListResponse _self;
  final $Res Function(PlansListResponse) _then;

/// Create a copy of PlansListResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? configs = null,}) {
  return _then(PlansListResponse(
configs: null == configs ? _self.configs : configs // ignore: cast_nullable_to_non_nullable
as List<PlansResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [PlansListResponse].
extension PlansListResponsePatterns on PlansListResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlansListResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlansListResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlansListResponse value)  $default,){
final _that = this;
switch (_that) {
case _PlansListResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlansListResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PlansListResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "configs")  List<PlansResponse> configs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlansListResponse() when $default != null:
return $default(_that.configs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "configs")  List<PlansResponse> configs)  $default,) {final _that = this;
switch (_that) {
case _PlansListResponse():
return $default(_that.configs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "configs")  List<PlansResponse> configs)?  $default,) {final _that = this;
switch (_that) {
case _PlansListResponse() when $default != null:
return $default(_that.configs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlansListResponse implements PlansListResponse {
  const _PlansListResponse({@JsonKey(name: "configs") required  List<PlansResponse> configs}): _configs = configs;
  factory _PlansListResponse.fromJson(Map<String, dynamic> json) => _$PlansListResponseFromJson(json);

 final  List<PlansResponse> _configs;
@override@JsonKey(name: "configs") List<PlansResponse> get configs {
  if (_configs is EqualUnmodifiableListView) return _configs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_configs);
}


/// Create a copy of PlansListResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlansListResponseCopyWith<_PlansListResponse> get copyWith => __$PlansListResponseCopyWithImpl<_PlansListResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlansListResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlansListResponse&&const DeepCollectionEquality().equals(other.configs, _configs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_configs));
}

@override
String toString() {
    return 'PlansListResponse(configs: $configs)';
}


}

/// @nodoc
abstract mixin class _$PlansListResponseCopyWith<$Res> implements $PlansListResponseCopyWith<$Res> {
  factory _$PlansListResponseCopyWith(_PlansListResponse value, $Res Function(_PlansListResponse) _then) = __$PlansListResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "configs") List<PlansResponse> configs
});




}
/// @nodoc
class __$PlansListResponseCopyWithImpl<$Res>
    implements _$PlansListResponseCopyWith<$Res> {
  __$PlansListResponseCopyWithImpl(this._self, this._then);

  final _PlansListResponse _self;
  final $Res Function(_PlansListResponse) _then;

/// Create a copy of PlansListResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? configs = null,}) {
  return _then(_PlansListResponse(
configs: null == configs ? _self._configs : configs // ignore: cast_nullable_to_non_nullable
as List<PlansResponse>,
  ));
}


}

// dart format on
