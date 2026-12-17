// Stories from tips: stable ids, look, text size and time on screen, which
// stories are shown, and the marks kept on the device.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/stories/application/stories_provider.dart';
import 'package:defyx_vpn/features/stories/application/story_marks.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';

const _translate = {
  'fa': {'desc': 'نکته'},
  'ru': {'desc': 'Совет'},
};

void main() {
  group('Story', () {
    test('a campaign tip keeps its campaign as id', () {
      expect(Story(const Hint(message: 'A', campaign: 'cmp_1')).id, 'cmp_1');
    });

    test('a hand-written tip has the same id in every language', () {
      final en = Story(const Hint(message: 'Tip', translate: _translate));
      final fa = Story(const Hint(message: 'نکته', translate: _translate));
      expect(en.id, fa.id);
      expect(en.id, startsWith('tip-'));
      expect(Story(const Hint(message: 'Other')).id, isNot(en.id));
      expect(en.look, fa.look);
    });

    test('text size by length: slogan, tip, long text', () {
      expect(storyTextStyleFor('Safer. More private. Defyx!').size, 50);
      expect(storyTextStyleFor('a' * 118).size, 30);
      expect(storyTextStyleFor('a' * 200).size, 20);
    });

    test('time on screen grows with the words, within 5 to 20 seconds', () {
      Duration of(int words) =>
          Story(Hint(message: List.filled(words, 'word').join(' '))).duration;
      expect(of(1), minStoryDuration);
      expect(of(20), const Duration(seconds: 9));
      expect(of(200), maxStoryDuration);
    });
  });

  test(
    'stories leave out muted ones and repeats; start at the first unseen',
    () {
      final a = Story(const Hint(message: 'A', campaign: 'a'));
      final b = Story(const Hint(message: 'B', campaign: 'b'));
      final c = Story(const Hint(message: 'C', campaign: 'c'));
      final shown = storiesFrom([a, b, a, c], muted: {'b'});
      expect(shown.map((s) => s.id), ['a', 'c']);
      expect(firstUnseenIndex(shown, {'a'}), 1);
      expect(firstUnseenIndex(shown, {'a', 'c'}), 0);
    },
  );

  test('a set of marks keeps the newest ${StoryMarks.maxIds} ids', () {
    var ids = <String>{};
    for (var i = 0; i < StoryMarks.maxIds + 5; i++) {
      ids = withId(ids, 'id$i');
    }
    expect(ids.length, StoryMarks.maxIds);
    expect(ids.first, 'id5');
    expect(withId(ids, 'id5').last, 'id5');
  });

  group('StoryMarksNotifier', () {
    late FakeSecureStorage storage;
    late ProviderContainer container;

    setUp(() {
      storage = FakeSecureStorage();
      container = ProviderContainer(
        overrides: [secureStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);
    });

    StoryMarksNotifier marks() => container.read(storyMarksProvider.notifier);

    test('seen, liked and muted are kept on the device', () async {
      await container.read(storyMarksProvider.future);
      await marks().markSeen('a');
      await marks().toggleLiked('a');
      await marks().mute('b');
      final reloaded = ProviderContainer(
        overrides: [secureStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(reloaded.dispose);
      final loaded = await reloaded.read(storyMarksProvider.future);
      expect(loaded.seen, {'a'});
      expect(loaded.liked, {'a'});
      expect(loaded.muted, {'b'});

      await marks().toggleLiked('a');
      expect(container.read(storyMarksProvider).value!.liked, isEmpty);
    });

    test('a refused write keeps the marks for this run', () async {
      storage.failWrites = true;
      await marks().markSeen('a');
      expect(container.read(storyMarksProvider).value!.seen, {'a'});
      expect(storage.values.containsKey(storyMarksKey), isFalse);
    });

    test('a damaged entry reads as no marks', () async {
      storage.values[storyMarksKey] = '{"seen": 3, "liked": ["x", 4]}';
      final loaded = await container.read(storyMarksProvider.future);
      expect(loaded.seen, isEmpty);
      expect(loaded.liked, {'x'});
    });
  });
}
