import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/stories/application/story_marks.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The stories still to show: for now the tips that fit this phone, in the
/// app's language (selectedHintsProvider), without those already seen
/// once and those the user muted.
final storiesProvider = FutureProvider<List<Story>>((ref) async {
  final hints = await ref.watch(selectedHintsProvider.future);
  final marks = await ref.watch(storyMarksProvider.future);
  return storiesFrom(hints.map(Story.new), marks);
});

/// [stories] without repeats and without those [marks] rule out: seen,
/// muted, or of a muted topic.
List<Story> storiesFrom(Iterable<Story> stories, StoryMarks marks) {
  final ids = <String>{};
  return [
    for (final story in stories)
      if (!marks.seen.contains(story.id) &&
          !marks.muted.contains(story.id) &&
          !marks.mutedTopics.contains(story.topic?.id) &&
          ids.add(story.id))
        story,
  ];
}

/// True while a story waits to be seen: the info button then wears the
/// story ring and opens the stories. Never while stories are hidden, so
/// none is loaded.
final hasUnseenStoryProvider = Provider<bool>(
  (ref) =>
      AppFeatures.stories &&
      (ref.watch(storiesProvider).valueOrNull?.isNotEmpty ?? false),
);
