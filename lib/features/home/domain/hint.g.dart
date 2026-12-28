// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hint.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HintTranslation _$HintTranslationFromJson(Map<String, dynamic> json) =>
    _HintTranslation(
      title: json['title'] as String?,
      desc: json['desc'] as String,
    );

Map<String, dynamic> _$HintTranslationToJson(_HintTranslation instance) =>
    <String, dynamic>{'title': instance.title, 'desc': instance.desc};

_Hint _$HintFromJson(Map<String, dynamic> json) => _Hint(
  title: json['title'] as String?,
  message: json['desc'] as String,
  translate: json['translate'] as Map<String, dynamic>?,
  url: json['url'] as String?,
  campaign: json['growth'] as String?,
  tags: hintTagsFromJson(json['tags']),
  story: hintStoryFromJson(json['story']),
  topic: hintTopicFromJson(json['topic']),
  audience: hintAudienceFromJson(json['audience']),
  until: hintUntilFromJson(json['until']),
  emergency: json['emergency'] == null
      ? false
      : hintEmergencyFromJson(json['emergency']),
);

Map<String, dynamic> _$HintToJson(_Hint instance) => <String, dynamic>{
  'title': instance.title,
  'desc': instance.message,
  'translate': instance.translate,
  'url': instance.url,
  'growth': instance.campaign,
  'tags': instance.tags,
  'story': hintStoryToJson(instance.story),
  'topic': hintTopicToJson(instance.topic),
  'audience': hintAudienceToJson(instance.audience),
  'until': instance.until?.toIso8601String(),
  'emergency': instance.emergency,
};
