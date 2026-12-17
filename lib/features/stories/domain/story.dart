import 'dart:convert';

import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/data/models/hint_story.dart';
import 'package:defyx_vpn/features/stories/domain/story_look.dart';

export 'package:defyx_vpn/features/stories/domain/story_look.dart';

/// What a story shows: a video (Figma Story#1–#2 with a moving picture), a
/// picture (Story#1–#2), or its text on its colors (Story#3–#5).
enum StoryKind { video, image, text }

/// One story: for now a tip from api.json `tips`, shown full screen.
class Story {
  Story(this.hint) : id = storyIdFor(hint);

  /// The tip, already in the app's language.
  final Hint hint;

  /// Stays the same in every language and across app starts.
  final String id;

  StoryLook get look => StoryLook.of(hint.story, id);

  /// The tip's text: what a text story shows, and what a picture or video
  /// is read out as (and shown as, if it can't load).
  String get text => hint.message;

  /// The topic the user can stop all at once; null for a lone tip.
  HintTopic? get topic => hint.topic;

  String? get video => safeMediaUrl(hint.story?.video);
  String? get image => safeMediaUrl(hint.story?.image);

  StoryKind get kind => video != null
      ? StoryKind.video
      : image != null
      ? StoryKind.image
      : StoryKind.text;

  /// How long a text stays: a few seconds plus reading time, between
  /// [minStoryDuration] and [maxStoryDuration].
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

/// How long a picture stays.
const imageStoryDuration = Duration(seconds: 6);

/// The longest a video plays before the next story.
const maxVideoStoryDuration = Duration(seconds: 60);

/// [url] when the app may load a story's picture or video from it: https
/// with a host and no user name. Anything else would reach the image and
/// video loaders as a file or another scheme.
String? safeMediaUrl(String? url) {
  final trimmed = url?.trim() ?? '';
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return trimmed;
}

/// A tip's story id: its Growth Center campaign, else a hash of its texts
/// in every language. The texts, not the shown one: [Hint.message] is
/// already translated, while [Hint.translate] is the same in all languages.
String storyIdFor(Hint hint) {
  final campaign = hint.campaign;
  if (campaign != null && campaign.isNotEmpty) return campaign;
  final source = hint.translate != null
      ? jsonEncode(hint.translate)
      : '${hint.title ?? ''}|${hint.message}';
  return 'tip-${fnv1a(source).toRadixString(16)}';
}

/// [stories] after the user muted the one at [index]: without its topic
/// (or without it alone, when it has none), with where the story after it
/// now is.
({List<Story> left, int next}) storiesAfterMute(
  List<Story> stories,
  int index,
) {
  final muted = stories[index];
  final topic = muted.topic?.id;
  bool goes(Story s) => topic == null ? s.id == muted.id : s.topic?.id == topic;
  return (
    left: [
      for (final s in stories)
        if (!goes(s)) s,
    ],
    next: stories.take(index).where((s) => !goes(s)).length,
  );
}
