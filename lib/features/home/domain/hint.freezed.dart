// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hint.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HintTranslation {

@JsonKey(name: "title") String? get title;@JsonKey(name: "desc") String get desc;
/// Create a copy of HintTranslation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HintTranslationCopyWith<HintTranslation> get copyWith => _$HintTranslationCopyWithImpl<HintTranslation>(this as HintTranslation, _$identity);

  /// Serializes this HintTranslation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HintTranslation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HintTranslation&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.desc, _this.desc) || other.desc == _this.desc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HintTranslation;
  return Object.hash(runtimeType,_this.title,_this.desc);
}

@override
String toString() {
  final _this = this as HintTranslation;
  return 'HintTranslation(title: ${_this.title}, desc: ${_this.desc})';
}


}

/// @nodoc
abstract mixin class $HintTranslationCopyWith<$Res>  {
  factory $HintTranslationCopyWith(HintTranslation value, $Res Function(HintTranslation) _then) = _$HintTranslationCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "title") String? title,@JsonKey(name: "desc") String desc
});




}
/// @nodoc
class _$HintTranslationCopyWithImpl<$Res>
    implements $HintTranslationCopyWith<$Res> {
  _$HintTranslationCopyWithImpl(this._self, this._then);

  final HintTranslation _self;
  final $Res Function(HintTranslation) _then;

/// Create a copy of HintTranslation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? desc = null,}) {
  return _then(HintTranslation(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,desc: null == desc ? _self.desc : desc // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HintTranslation].
extension HintTranslationPatterns on HintTranslation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HintTranslation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HintTranslation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HintTranslation value)  $default,){
final _that = this;
switch (_that) {
case _HintTranslation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HintTranslation value)?  $default,){
final _that = this;
switch (_that) {
case _HintTranslation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "title")  String? title, @JsonKey(name: "desc")  String desc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HintTranslation() when $default != null:
return $default(_that.title,_that.desc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "title")  String? title, @JsonKey(name: "desc")  String desc)  $default,) {final _that = this;
switch (_that) {
case _HintTranslation():
return $default(_that.title,_that.desc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "title")  String? title, @JsonKey(name: "desc")  String desc)?  $default,) {final _that = this;
switch (_that) {
case _HintTranslation() when $default != null:
return $default(_that.title,_that.desc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HintTranslation implements HintTranslation {
  const _HintTranslation({@JsonKey(name: "title") this.title, @JsonKey(name: "desc") required this.desc});
  factory _HintTranslation.fromJson(Map<String, dynamic> json) => _$HintTranslationFromJson(json);

@override@JsonKey(name: "title") final  String? title;
@override@JsonKey(name: "desc") final  String desc;

/// Create a copy of HintTranslation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HintTranslationCopyWith<_HintTranslation> get copyWith => __$HintTranslationCopyWithImpl<_HintTranslation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HintTranslationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HintTranslation&&(identical(other.title, title) || other.title == title)&&(identical(other.desc, desc) || other.desc == desc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,desc);
}

@override
String toString() {
    return 'HintTranslation(title: $title, desc: $desc)';
}


}

/// @nodoc
abstract mixin class _$HintTranslationCopyWith<$Res> implements $HintTranslationCopyWith<$Res> {
  factory _$HintTranslationCopyWith(_HintTranslation value, $Res Function(_HintTranslation) _then) = __$HintTranslationCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "title") String? title,@JsonKey(name: "desc") String desc
});




}
/// @nodoc
class __$HintTranslationCopyWithImpl<$Res>
    implements _$HintTranslationCopyWith<$Res> {
  __$HintTranslationCopyWithImpl(this._self, this._then);

  final _HintTranslation _self;
  final $Res Function(_HintTranslation) _then;

/// Create a copy of HintTranslation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? desc = null,}) {
  return _then(_HintTranslation(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,desc: null == desc ? _self.desc : desc // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Hint {

@JsonKey(name: "title") String? get title;@JsonKey(name: "desc") String get message;@JsonKey(name: "translate") Map<String, dynamic>? get translate;@JsonKey(name: "url") String? get url;@JsonKey(name: "growth") String? get campaign;@JsonKey(name: "tags", fromJson: hintTagsFromJson) List<String>? get tags;@JsonKey(name: "story", fromJson: hintStoryFromJson, toJson: hintStoryToJson) HintStory? get story;@JsonKey(name: "topic", fromJson: hintTopicFromJson, toJson: hintTopicToJson) HintTopic? get topic;@JsonKey(name: "audience", fromJson: hintAudienceFromJson, toJson: hintAudienceToJson) HintAudience? get audience;@JsonKey(name: "until", fromJson: hintUntilFromJson) DateTime? get until;@JsonKey(name: "emergency", fromJson: hintEmergencyFromJson) bool get emergency;
/// Create a copy of Hint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HintCopyWith<Hint> get copyWith => _$HintCopyWithImpl<Hint>(this as Hint, _$identity);

  /// Serializes this Hint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Hint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Hint&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.translate, _this.translate)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.campaign, _this.campaign) || other.campaign == _this.campaign)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.story, _this.story) || other.story == _this.story)&&(identical(other.topic, _this.topic) || other.topic == _this.topic)&&(identical(other.audience, _this.audience) || other.audience == _this.audience)&&(identical(other.until, _this.until) || other.until == _this.until)&&(identical(other.emergency, _this.emergency) || other.emergency == _this.emergency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Hint;
  return Object.hash(runtimeType,_this.title,_this.message,const DeepCollectionEquality().hash(_this.translate),_this.url,_this.campaign,const DeepCollectionEquality().hash(_this.tags),_this.story,_this.topic,_this.audience,_this.until,_this.emergency);
}

@override
String toString() {
  final _this = this as Hint;
  return 'Hint(title: ${_this.title}, message: ${_this.message}, translate: ${_this.translate}, url: ${_this.url}, campaign: ${_this.campaign}, tags: ${_this.tags}, story: ${_this.story}, topic: ${_this.topic}, audience: ${_this.audience}, until: ${_this.until}, emergency: ${_this.emergency})';
}


}

/// @nodoc
abstract mixin class $HintCopyWith<$Res>  {
  factory $HintCopyWith(Hint value, $Res Function(Hint) _then) = _$HintCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "title") String? title,@JsonKey(name: "desc") String message,@JsonKey(name: "translate") Map<String, dynamic>? translate,@JsonKey(name: "url") String? url,@JsonKey(name: "growth") String? campaign,@JsonKey(name: "tags", fromJson: hintTagsFromJson) List<String>? tags,@JsonKey(name: "story", fromJson: hintStoryFromJson, toJson: hintStoryToJson) HintStory? story,@JsonKey(name: "topic", fromJson: hintTopicFromJson, toJson: hintTopicToJson) HintTopic? topic,@JsonKey(name: "audience", fromJson: hintAudienceFromJson, toJson: hintAudienceToJson) HintAudience? audience,@JsonKey(name: "until", fromJson: hintUntilFromJson) DateTime? until,@JsonKey(name: "emergency", fromJson: hintEmergencyFromJson) bool emergency
});




}
/// @nodoc
class _$HintCopyWithImpl<$Res>
    implements $HintCopyWith<$Res> {
  _$HintCopyWithImpl(this._self, this._then);

  final Hint _self;
  final $Res Function(Hint) _then;

/// Create a copy of Hint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? message = null,Object? translate = freezed,Object? url = freezed,Object? campaign = freezed,Object? tags = freezed,Object? story = freezed,Object? topic = freezed,Object? audience = freezed,Object? until = freezed,Object? emergency = null,}) {
  return _then(Hint(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,translate: freezed == translate ? _self.translate : translate // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,campaign: freezed == campaign ? _self.campaign : campaign // ignore: cast_nullable_to_non_nullable
as String?,tags: freezed == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>?,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as HintStory?,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as HintTopic?,audience: freezed == audience ? _self.audience : audience // ignore: cast_nullable_to_non_nullable
as HintAudience?,until: freezed == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime?,emergency: null == emergency ? _self.emergency : emergency // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Hint].
extension HintPatterns on Hint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Hint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Hint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Hint value)  $default,){
final _that = this;
switch (_that) {
case _Hint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Hint value)?  $default,){
final _that = this;
switch (_that) {
case _Hint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: "title")  String? title, @JsonKey(name: "desc")  String message, @JsonKey(name: "translate")  Map<String, dynamic>? translate, @JsonKey(name: "url")  String? url, @JsonKey(name: "growth")  String? campaign, @JsonKey(name: "tags", fromJson: hintTagsFromJson)  List<String>? tags, @JsonKey(name: "story", fromJson: hintStoryFromJson, toJson: hintStoryToJson)  HintStory? story, @JsonKey(name: "topic", fromJson: hintTopicFromJson, toJson: hintTopicToJson)  HintTopic? topic, @JsonKey(name: "audience", fromJson: hintAudienceFromJson, toJson: hintAudienceToJson)  HintAudience? audience, @JsonKey(name: "until", fromJson: hintUntilFromJson)  DateTime? until, @JsonKey(name: "emergency", fromJson: hintEmergencyFromJson)  bool emergency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Hint() when $default != null:
return $default(_that.title,_that.message,_that.translate,_that.url,_that.campaign,_that.tags,_that.story,_that.topic,_that.audience,_that.until,_that.emergency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: "title")  String? title, @JsonKey(name: "desc")  String message, @JsonKey(name: "translate")  Map<String, dynamic>? translate, @JsonKey(name: "url")  String? url, @JsonKey(name: "growth")  String? campaign, @JsonKey(name: "tags", fromJson: hintTagsFromJson)  List<String>? tags, @JsonKey(name: "story", fromJson: hintStoryFromJson, toJson: hintStoryToJson)  HintStory? story, @JsonKey(name: "topic", fromJson: hintTopicFromJson, toJson: hintTopicToJson)  HintTopic? topic, @JsonKey(name: "audience", fromJson: hintAudienceFromJson, toJson: hintAudienceToJson)  HintAudience? audience, @JsonKey(name: "until", fromJson: hintUntilFromJson)  DateTime? until, @JsonKey(name: "emergency", fromJson: hintEmergencyFromJson)  bool emergency)  $default,) {final _that = this;
switch (_that) {
case _Hint():
return $default(_that.title,_that.message,_that.translate,_that.url,_that.campaign,_that.tags,_that.story,_that.topic,_that.audience,_that.until,_that.emergency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: "title")  String? title, @JsonKey(name: "desc")  String message, @JsonKey(name: "translate")  Map<String, dynamic>? translate, @JsonKey(name: "url")  String? url, @JsonKey(name: "growth")  String? campaign, @JsonKey(name: "tags", fromJson: hintTagsFromJson)  List<String>? tags, @JsonKey(name: "story", fromJson: hintStoryFromJson, toJson: hintStoryToJson)  HintStory? story, @JsonKey(name: "topic", fromJson: hintTopicFromJson, toJson: hintTopicToJson)  HintTopic? topic, @JsonKey(name: "audience", fromJson: hintAudienceFromJson, toJson: hintAudienceToJson)  HintAudience? audience, @JsonKey(name: "until", fromJson: hintUntilFromJson)  DateTime? until, @JsonKey(name: "emergency", fromJson: hintEmergencyFromJson)  bool emergency)?  $default,) {final _that = this;
switch (_that) {
case _Hint() when $default != null:
return $default(_that.title,_that.message,_that.translate,_that.url,_that.campaign,_that.tags,_that.story,_that.topic,_that.audience,_that.until,_that.emergency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Hint implements Hint {
  const _Hint({@JsonKey(name: "title") this.title, @JsonKey(name: "desc") required this.message, @JsonKey(name: "translate")  Map<String, dynamic>? translate, @JsonKey(name: "url") this.url, @JsonKey(name: "growth") this.campaign, @JsonKey(name: "tags", fromJson: hintTagsFromJson)  List<String>? tags, @JsonKey(name: "story", fromJson: hintStoryFromJson, toJson: hintStoryToJson) this.story, @JsonKey(name: "topic", fromJson: hintTopicFromJson, toJson: hintTopicToJson) this.topic, @JsonKey(name: "audience", fromJson: hintAudienceFromJson, toJson: hintAudienceToJson) this.audience, @JsonKey(name: "until", fromJson: hintUntilFromJson) this.until, @JsonKey(name: "emergency", fromJson: hintEmergencyFromJson) this.emergency = false}): _translate = translate,_tags = tags;
  factory _Hint.fromJson(Map<String, dynamic> json) => _$HintFromJson(json);

@override@JsonKey(name: "title") final  String? title;
@override@JsonKey(name: "desc") final  String message;
 final  Map<String, dynamic>? _translate;
@override@JsonKey(name: "translate") Map<String, dynamic>? get translate {
  final value = _translate;
  if (value == null) return null;
  if (_translate is EqualUnmodifiableMapView) return _translate;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(name: "url") final  String? url;
@override@JsonKey(name: "growth") final  String? campaign;
 final  List<String>? _tags;
@override@JsonKey(name: "tags", fromJson: hintTagsFromJson) List<String>? get tags {
  final value = _tags;
  if (value == null) return null;
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: "story", fromJson: hintStoryFromJson, toJson: hintStoryToJson) final  HintStory? story;
@override@JsonKey(name: "topic", fromJson: hintTopicFromJson, toJson: hintTopicToJson) final  HintTopic? topic;
@override@JsonKey(name: "audience", fromJson: hintAudienceFromJson, toJson: hintAudienceToJson) final  HintAudience? audience;
@override@JsonKey(name: "until", fromJson: hintUntilFromJson) final  DateTime? until;
@override@JsonKey(name: "emergency", fromJson: hintEmergencyFromJson) final  bool emergency;

/// Create a copy of Hint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HintCopyWith<_Hint> get copyWith => __$HintCopyWithImpl<_Hint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HintToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Hint&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.translate, _translate)&&(identical(other.url, url) || other.url == url)&&(identical(other.campaign, campaign) || other.campaign == campaign)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.story, story) || other.story == story)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.audience, audience) || other.audience == audience)&&(identical(other.until, until) || other.until == until)&&(identical(other.emergency, emergency) || other.emergency == emergency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,message,const DeepCollectionEquality().hash(_translate),url,campaign,const DeepCollectionEquality().hash(_tags),story,topic,audience,until,emergency);
}

@override
String toString() {
    return 'Hint(title: $title, message: $message, translate: $translate, url: $url, campaign: $campaign, tags: $tags, story: $story, topic: $topic, audience: $audience, until: $until, emergency: $emergency)';
}


}

/// @nodoc
abstract mixin class _$HintCopyWith<$Res> implements $HintCopyWith<$Res> {
  factory _$HintCopyWith(_Hint value, $Res Function(_Hint) _then) = __$HintCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "title") String? title,@JsonKey(name: "desc") String message,@JsonKey(name: "translate") Map<String, dynamic>? translate,@JsonKey(name: "url") String? url,@JsonKey(name: "growth") String? campaign,@JsonKey(name: "tags", fromJson: hintTagsFromJson) List<String>? tags,@JsonKey(name: "story", fromJson: hintStoryFromJson, toJson: hintStoryToJson) HintStory? story,@JsonKey(name: "topic", fromJson: hintTopicFromJson, toJson: hintTopicToJson) HintTopic? topic,@JsonKey(name: "audience", fromJson: hintAudienceFromJson, toJson: hintAudienceToJson) HintAudience? audience,@JsonKey(name: "until", fromJson: hintUntilFromJson) DateTime? until,@JsonKey(name: "emergency", fromJson: hintEmergencyFromJson) bool emergency
});




}
/// @nodoc
class __$HintCopyWithImpl<$Res>
    implements _$HintCopyWith<$Res> {
  __$HintCopyWithImpl(this._self, this._then);

  final _Hint _self;
  final $Res Function(_Hint) _then;

/// Create a copy of Hint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? message = null,Object? translate = freezed,Object? url = freezed,Object? campaign = freezed,Object? tags = freezed,Object? story = freezed,Object? topic = freezed,Object? audience = freezed,Object? until = freezed,Object? emergency = null,}) {
  return _then(_Hint(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,translate: freezed == translate ? _self._translate : translate // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,campaign: freezed == campaign ? _self.campaign : campaign // ignore: cast_nullable_to_non_nullable
as String?,tags: freezed == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>?,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as HintStory?,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as HintTopic?,audience: freezed == audience ? _self.audience : audience // ignore: cast_nullable_to_non_nullable
as HintAudience?,until: freezed == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime?,emergency: null == emergency ? _self.emergency : emergency // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
