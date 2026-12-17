import 'package:flutter/foundation.dart';

/// How a tip looks as a story, from its api.json `story` key:
///
/// ```json
/// "story": {
///   "image": "https://…/robot.webp",
///   "video": "https://…/robot.mp4",
///   "color": "#512800",
///   "background": "#FFC927"
/// }
/// ```
///
/// Every key is optional. With `video` the story plays it (`image` is shown
/// where video can't play); with only `image` it shows the picture; else
/// it shows the tip's text in `color` on `background`. Bad values are left
/// out, so one never drops the whole tip list.
class HintStory {
  const HintStory({this.image, this.video, this.color, this.background});

  final String? image;
  final String? video;

  /// `#RRGGBB` or `#AARRGGBB`.
  final String? color;
  final String? background;

  static HintStory? fromJson(Object? json) {
    if (json is! Map) return null;
    final story = HintStory(
      image: _text(json['image']),
      video: _text(json['video']),
      color: _text(json['color']),
      background: _text(json['background']),
    );
    return story.isEmpty ? null : story;
  }

  bool get isEmpty =>
      image == null && video == null && color == null && background == null;

  Map<String, dynamic> toJson() => {
    if (image != null) 'image': image,
    if (video != null) 'video': video,
    if (color != null) 'color': color,
    if (background != null) 'background': background,
  };

  @override
  bool operator ==(Object other) =>
      other is HintStory &&
      other.image == image &&
      other.video == video &&
      other.color == color &&
      other.background == background;

  @override
  int get hashCode => Object.hash(image, video, color, background);

  @override
  String toString() => 'HintStory(${toJson()})';
}

/// The subject a tip belongs to, from its api.json `topic` key:
/// `{"id": "tutorials", "name": "Tutorials", "translate": {"fa": "آموزش"}}`.
/// The user can stop all stories of a topic at once.
class HintTopic {
  const HintTopic({required this.id, required this.name, this.translate});

  final String id;
  final String name;

  /// The name by language code.
  final Map<String, String>? translate;

  static HintTopic? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = _text(json['id']);
    final name = _text(json['name']);
    if (id == null || name == null) return null;
    final translate = json['translate'];
    return HintTopic(
      id: id,
      name: name,
      translate: translate is Map
          ? {
              for (final MapEntry(:key, :value) in translate.entries)
                if (key is String && _text(value) != null) key: _text(value)!,
            }
          : null,
    );
  }

  /// The name in [language], else the default one.
  String nameIn(String language) => translate?[language] ?? name;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (translate != null) 'translate': translate,
  };

  @override
  bool operator ==(Object other) =>
      other is HintTopic &&
      other.id == id &&
      other.name == name &&
      mapEquals(other.translate, translate);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    Object.hashAllUnordered(
      translate?.entries.map((e) => Object.hash(e.key, e.value)) ?? const [],
    ),
  );

  @override
  String toString() => 'HintTopic(${toJson()})';
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

HintStory? hintStoryFromJson(Object? json) => HintStory.fromJson(json);

Object? hintStoryToJson(HintStory? story) => story?.toJson();

HintTopic? hintTopicFromJson(Object? json) => HintTopic.fromJson(json);

Object? hintTopicToJson(HintTopic? topic) => topic?.toJson();
