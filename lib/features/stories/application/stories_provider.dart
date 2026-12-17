import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/stories/application/story_marks.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The stories to show: for now the tips that fit this phone, in the app's
/// language (selectedHintsProvider), without those the user muted.
final storiesProvider = FutureProvider<List<Story>>((ref) async {
  final hints = await ref.watch(selectedHintsProvider.future);
  final marks = await ref.watch(storyMarksProvider.future);
  return storiesFrom(hints.map(Story.new), muted: marks.muted);
});

/// [stories] without the [muted] ones and without repeats.
List<Story> storiesFrom(Iterable<Story> stories, {required Set<String> muted}) {
  final ids = <String>{};
  return [
    for (final story in stories)
      if (!muted.contains(story.id) && ids.add(story.id)) story,
  ];
}

/// True while a story the user hasn't seen is waiting: the info button
/// then wears the story ring and opens the stories.
final hasUnseenStoryProvider = Provider<bool>((ref) {
  final stories = ref.watch(storiesProvider).valueOrNull;
  final seen = ref.watch(storyMarksProvider).valueOrNull?.seen;
  if (stories == null || seen == null) return false;
  return stories.any((story) => !seen.contains(story.id));
});

/// Where the viewer starts: the first story not seen yet.
int firstUnseenIndex(List<Story> stories, Set<String> seen) {
  final index = stories.indexWhere((story) => !seen.contains(story.id));
  return index < 0 ? 0 : index;
}
