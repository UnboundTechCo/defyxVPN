import 'package:freezed_annotation/freezed_annotation.dart';

part 'hint.freezed.dart';
part 'hint.g.dart';

@freezed
abstract class HintTranslation with _$HintTranslation {
  const factory HintTranslation({
    @JsonKey(name: "title") String? title,
    @JsonKey(name: "desc") required String desc,
  }) = _HintTranslation;

  factory HintTranslation.fromJson(Map<String, dynamic> json) =>
      _$HintTranslationFromJson(json);
}

/// One tip of the main screen's tip box, from api.json `tips`.
///
/// [url] makes the tip open a page or a mail to us when tapped (see
/// `safeTipLink`). [campaign] is set on tips the Growth Center publishes
/// (their `growth` key), so taps can be counted per campaign. [tags] say
/// where the tip fits (`tip_tags.dart`).
@freezed
abstract class Hint with _$Hint {
  const factory Hint({
    @JsonKey(name: "title") String? title,
    @JsonKey(name: "desc") required String message,
    @JsonKey(name: "translate") Map<String, dynamic>? translate,
    @JsonKey(name: "url") String? url,
    @JsonKey(name: "growth") String? campaign,
    @JsonKey(name: "tags", fromJson: hintTagsFromJson) List<String>? tags,
  }) = _Hint;

  factory Hint.fromJson(Map<String, dynamic> json) => _$HintFromJson(json);
}

/// The strings of a tip's `tags`; anything else is left out, so a bad
/// value never drops the whole tip list.
List<String>? hintTagsFromJson(Object? value) =>
    value is List ? value.whereType<String>().toList() : null;
