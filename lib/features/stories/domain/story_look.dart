import 'dart:convert';
import 'dart:ui';

import 'package:defyx_vpn/features/home/data/models/hint_story.dart';

/// A text story's colors: the tip's own when it sets them, else one of the
/// Figma looks (Story#3, #4 and #5).
class StoryLook {
  const StoryLook(this.background, this.text);

  final Color background;
  final Color text;

  static const yellow = StoryLook(Color(0xFFFFC927), Color(0xFF512800));
  static const grey = StoryLook(Color(0xFF767676), Color(0xFFFFFFFF));
  static const light = StoryLook(Color(0xFFF3F2F2), Color(0xFF2C2C2C));
  static const all = [yellow, grey, light];

  static const _darkText = Color(0xFF2C2C2C);
  static const _lightText = Color(0xFFFFFFFF);

  /// The same default look for a story every time it is shown.
  static StoryLook forId(String id) => all[fnv1a(id) % all.length];

  /// [story]'s colors over the default look of [id]. A background set
  /// alone gets a text color that reads on it.
  static StoryLook of(HintStory? story, String id) {
    final base = forId(id);
    final background = parseStoryColor(story?.background);
    final text = parseStoryColor(story?.color);
    return StoryLook(
      background ?? base.background,
      text ?? (background == null ? base.text : readableOn(background)),
    );
  }

  /// Dark text on a light [background], white on a dark one.
  static Color readableOn(Color background) =>
      background.computeLuminance() > 0.4 ? _darkText : _lightText;

  @override
  bool operator ==(Object other) =>
      other is StoryLook &&
      other.background == background &&
      other.text == text;

  @override
  int get hashCode => Object.hash(background, text);
}

final _hexColor = RegExp(r'^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$');

/// `#RRGGBB` or `#AARRGGBB` as a color; null for anything else.
Color? parseStoryColor(String? value) {
  if (value == null || !_hexColor.hasMatch(value)) return null;
  final hex = value.substring(1);
  return Color(int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16));
}

/// 32-bit FNV-1a: short, stable ids without a crypto package.
int fnv1a(String text) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(text)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}
