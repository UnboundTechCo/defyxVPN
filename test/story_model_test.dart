// Stories from tips: stable ids, look and time on screen, which stories are
// shown (each once only), and the marks kept on the device.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:defyx_vpn/features/home/domain/hint_story.dart';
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

    test('time on screen grows with the words, within 6 to 30 seconds', () {
      Duration of(int words) =>
          Story(Hint(message: List.filled(words, 'word').join(' '))).duration;
      expect(of(1), minStoryDuration);
      expect(of(20), const Duration(seconds: 12));
      expect(of(200), maxStoryDuration);
    });

    test('Chinese counts two characters a word; marks count for none', () {
      expect(storyReadingWords('稍等一下'), 2);
      expect(storyReadingWords('让 Defyx 试试。'), 1 + 2);
      expect(storyReadingWords('go to Preference → Connection method'), 5);
      // The live zh tip: 46 characters, before 5 seconds.
      const tip = '稍等一下，让 Defyx 试试其他连接方式。想看看有哪些选项？打开设置里的「连接方式」就行。';
      expect(
        storyReadingTime(tip),
        greaterThanOrEqualTo(const Duration(seconds: 11)),
      );
    });
  });

  test('stories leave out seen and muted ones, muted topics and repeats', () {
    Story story(String id, [String? topic]) => Story(
      Hint(
        message: id,
        campaign: id,
        topic: topic == null ? null : HintTopic(id: topic, name: topic),
      ),
    );
    final shown = storiesFrom([
      story('a'),
      story('b'),
      story('a'),
      story('c'),
      story('d', 't'),
    ], const StoryMarks(seen: {'c'}, muted: {'b'}, mutedTopics: {'t'}));
    expect(shown.map((s) => s.id), ['a']);
  });

  group('an emergency story', () {
    Story story(String id, {bool emergency = false}) => Story(
      Hint(
        message: id,
        campaign: id,
        topic: const HintTopic(id: 't', name: 'T'),
        emergency: emergency,
      ),
    );

    test('shows although its topic is muted, but only once', () {
      final stories = [story('a'), story('b', emergency: true)];
      List<String> shown(StoryMarks marks) =>
          storiesFrom(stories, marks).map((s) => s.id).toList();
      expect(shown(const StoryMarks(mutedTopics: {'t'})), ['b']);
      expect(shown(const StoryMarks(mutedTopics: {'t'}, seen: {'b'})), isEmpty);
    });

    test('still plays after the bell stopped its topic', () {
      final stories = [story('a'), story('b'), story('c', emergency: true)];
      final (:left, :next) = storiesAfterMute(stories, 0);
      expect(left.map((s) => s.id), ['c']);
      expect(next, 0);
      // The bell on the emergency story itself takes it away too.
      final own = storiesAfterMute(stories, 2);
      expect(own.left, isEmpty);
      expect(own.next, 0);
    });
  });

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
      await marks().like('a');
      await marks().mute('b');
      await marks().muteTopic('tutorials');
      final reloaded = ProviderContainer(
        overrides: [secureStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(reloaded.dispose);
      final loaded = await reloaded.read(storyMarksProvider.future);
      expect(loaded.seen, {'a'});
      expect(loaded.liked, {'a'});
      expect(loaded.muted, {'b'});
      expect(loaded.mutedTopics, {'tutorials'});
      // Marks saved before the hold hint existed read as not learned.
      expect(loaded.pauseLearned, isFalse);

      // Liking again changes nothing.
      await marks().like('a');
      expect(container.read(storyMarksProvider).value!.liked, {'a'});
    });

    test('holding a story once is kept on the device', () async {
      await marks().learnPause();
      final reloaded = ProviderContainer(
        overrides: [secureStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(reloaded.dispose);
      expect(
        (await reloaded.read(storyMarksProvider.future)).pauseLearned,
        isTrue,
      );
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
