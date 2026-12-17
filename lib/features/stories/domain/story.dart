import 'dart:convert';
import 'dart:ui';

import 'package:defyx_vpn/features/home/data/models/hint.dart';

/// One story: for now a tip from api.json `tips`, shown full screen
/// (Figma "Story#3–#5").
class Story {
  Story(this.hint) : id = storyIdFor(hint);

  /// The tip, already in the app's language.
  final Hint hint;

  /// Stays the same in every language and across app starts.
  final String id;

  StoryLook get look => StoryLook.forId(id);

  String get text => hint.message;

  /// How long the story stays before the next one: a few seconds plus
  /// reading time, between [minStoryDuration] and [maxStoryDuration].
  Duration get duration {
    final words = text.trim().split(RegExp(r'\s+')).length;
    final ms = 3000 + 300 * words;
    return Duration(
      milliseconds: ms.clamp(
        minStoryDuration.inMilliseconds,
        maxStoryDuration.inMilliseconds,
      ),
    );
  }
}

const minStoryDuration = Duration(seconds: 5);
const maxStoryDuration = Duration(seconds: 20);

/// A tip's story id: its Growth Center campaign, else a hash of its texts
/// in every language. The texts, not the shown one: [Hint.message] is
/// already translated, while [Hint.translate] is the same in all languages.
String storyIdFor(Hint hint) {
  final campaign = hint.campaign;
  if (campaign != null && campaign.isNotEmpty) return campaign;
  final source = hint.translate != null
      ? jsonEncode(hint.translate)
      : '${hint.title ?? ''}|${hint.message}';
  return 'tip-${_fnv1a(source).toRadixString(16)}';
}

/// 32-bit FNV-1a: short, stable ids without a crypto package.
int _fnv1a(String text) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(text)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}

/// A text story's colors (Figma Story#3, #4 and #5).
class StoryLook {
  const StoryLook(this.background, this.text);

  final Color background;
  final Color text;

  static const yellow = StoryLook(Color(0xFFFFC927), Color(0xFF512800));
  static const grey = StoryLook(Color(0xFF767676), Color(0xFFFFFFFF));
  static const light = StoryLook(Color(0xFFF3F2F2), Color(0xFF2C2C2C));
  static const all = [yellow, grey, light];

  /// The same look for a story every time it is shown.
  static StoryLook forId(String id) => all[_fnv1a(id) % all.length];
}

/// The text's size and line height by its length: big for a slogan
/// (Story#3), smaller for a tip (#4) and for a long text (#5).
({double size, double height}) storyTextStyleFor(String text) {
  final length = text.trim().length;
  if (length <= 40) return (size: 50, height: 1.05);
  if (length <= 130) return (size: 30, height: 1.3);
  return (size: 20, height: 1.3);
}
