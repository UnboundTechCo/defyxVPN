import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the user did with stories, by story id (topics by topic id),
/// kept on the device only.
class StoryMarks {
  const StoryMarks({
    this.seen = const {},
    this.liked = const {},
    this.muted = const {},
    this.mutedTopics = const {},
    this.pauseLearned = false,
    this.pauseHintShown = false,
  });

  /// Stories shown once: they are not shown again.
  final Set<String> seen;
  final Set<String> liked;

  /// Stories without a topic the user asked not to see again.
  final Set<String> muted;

  /// Topics the user asked not to see stories of again.
  final Set<String> mutedTopics;

  /// The user has held a story to pause it, so the hint is no longer shown.
  final bool pauseLearned;

  /// The "Hold to pause" hint has been shown: it shows once per install.
  final bool pauseHintShown;

  /// Ids kept per set; the oldest go first. Tips come and go, so the sets
  /// would otherwise only grow.
  static const maxIds = 200;

  factory StoryMarks.fromJson(Map<String, dynamic> json) => StoryMarks(
    seen: _ids(json['seen']),
    liked: _ids(json['liked']),
    muted: _ids(json['muted']),
    mutedTopics: _ids(json['mutedTopics']),
    pauseLearned: json['pauseLearned'] == true,
    pauseHintShown: json['pauseHintShown'] == true,
  );

  Map<String, dynamic> toJson() => {
    'seen': seen.toList(),
    'liked': liked.toList(),
    'muted': muted.toList(),
    'mutedTopics': mutedTopics.toList(),
    'pauseLearned': pauseLearned,
    'pauseHintShown': pauseHintShown,
  };

  StoryMarks copyWith({
    Set<String>? seen,
    Set<String>? liked,
    Set<String>? muted,
    Set<String>? mutedTopics,
    bool? pauseLearned,
    bool? pauseHintShown,
  }) => StoryMarks(
    seen: seen ?? this.seen,
    liked: liked ?? this.liked,
    muted: muted ?? this.muted,
    mutedTopics: mutedTopics ?? this.mutedTopics,
    pauseLearned: pauseLearned ?? this.pauseLearned,
    pauseHintShown: pauseHintShown ?? this.pauseHintShown,
  );

  static Set<String> _ids(Object? value) =>
      value is List ? value.whereType<String>().toSet() : const {};
}

/// [ids] with [id] added last, at most [StoryMarks.maxIds] of them.
Set<String> withId(Set<String> ids, String id) {
  final next = {...ids}
    ..remove(id)
    ..add(id);
  return next.length > StoryMarks.maxIds
      ? next.skip(next.length - StoryMarks.maxIds).toSet()
      : next;
}

final storyMarksProvider =
    AsyncNotifierProvider<StoryMarksNotifier, StoryMarks>(
      StoryMarksNotifier.new,
    );

class StoryMarksNotifier extends AsyncNotifier<StoryMarks> {
  @override
  Future<StoryMarks> build() async {
    try {
      final json = await ref.read(secureStorageProvider).readMap(storyMarksKey);
      return StoryMarks.fromJson(json);
    } catch (e) {
      AppLog.error('Could not read story marks: $e');
      return const StoryMarks();
    }
  }

  Future<void> markSeen(String id) => _update(
    (m) => m.seen.contains(id) ? m : m.copyWith(seen: withId(m.seen, id)),
  );

  Future<void> toggleLiked(String id) => _update(
    (m) => m.copyWith(
      liked: m.liked.contains(id)
          ? ({...m.liked}..remove(id))
          : withId(m.liked, id),
    ),
  );

  Future<void> mute(String id) =>
      _update((m) => m.copyWith(muted: withId(m.muted, id)));

  Future<void> muteTopic(String topicId) =>
      _update((m) => m.copyWith(mutedTopics: withId(m.mutedTopics, topicId)));

  Future<void> learnPause() =>
      _update((m) => m.pauseLearned ? m : m.copyWith(pauseLearned: true));

  Future<void> markPauseHintShown() =>
      _update((m) => m.pauseHintShown ? m : m.copyWith(pauseHintShown: true));

  /// Changes run one after another, so one never undoes another (a mute
  /// and the next story's "seen" come at once).
  Future<void> _pending = Future.value();

  Future<void> _update(StoryMarks Function(StoryMarks) change) =>
      _pending = _pending.then((_) => _apply(change));

  Future<void> _apply(StoryMarks Function(StoryMarks) change) async {
    final current = await future;
    final next = change(current);
    if (identical(next, current)) return;
    state = AsyncData(next);
    try {
      await ref
          .read(secureStorageProvider)
          .writeMap(storyMarksKey, next.toJson());
    } catch (e) {
      // Kept in memory for this run; the keystore sometimes refuses writes.
      AppLog.error('Could not save story marks: $e');
    }
  }
}
