// What a story shows: its kind from the tip's `story` key, its colors,
// its text fitted to the screen in any language, and its topic.

import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/data/models/hint_story.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/domain/story_text_fit.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

Story _story({HintStory? story, HintTopic? topic, String id = 's'}) =>
    Story(Hint(message: 'Text', campaign: id, story: story, topic: topic));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('tips.json', () {
    test('reads story and topic, and leaves bad values out', () {
      final hint = Hint.fromJson({
        'desc': 'Tip',
        'story': {'image': ' https://a.example/p.webp ', 'color': '#FFFFFF'},
        'topic': {
          'id': 'tutorials',
          'name': 'Tutorials',
          'translate': {'fa': 'آموزش', 'ru': 3},
        },
      });
      expect(hint.story!.image, 'https://a.example/p.webp');
      expect(hint.story!.color, '#FFFFFF');
      expect(hint.topic!.nameIn('fa'), 'آموزش');
      expect(hint.topic!.nameIn('ru'), 'Tutorials');

      final bad = Hint.fromJson({
        'desc': 'Tip',
        'story': 3,
        'topic': {'id': 5, 'name': 'X'},
      });
      expect(bad.story, isNull);
      expect(bad.topic, isNull);
      expect(Hint.fromJson({'desc': 'Tip', 'story': {}}).story, isNull);
    });
  });

  group('kind', () {
    test('video before picture before text; only https', () {
      const video = 'https://cdn.example/v.mp4';
      const image = 'https://cdn.example/p.webp';
      expect(
        _story(
          story: const HintStory(video: video, image: image),
        ).kind,
        StoryKind.video,
      );
      expect(
        _story(story: const HintStory(image: image)).kind,
        StoryKind.image,
      );
      expect(_story().kind, StoryKind.text);
      for (final url in [
        'http://cdn.example/p.webp',
        'file:///etc/passwd',
        'https://user@cdn.example/p.webp',
        '',
      ]) {
        expect(_story(story: HintStory(image: url)).kind, StoryKind.text);
      }
    });
  });

  group('look', () {
    test('the tip sets its colors; a lone background gets readable text', () {
      final both = _story(
        story: const HintStory(color: '#112233', background: '#80FFFFFF'),
      ).look;
      expect(both.text, const Color(0xFF112233));
      expect(both.background, const Color(0x80FFFFFF));

      final dark = _story(story: const HintStory(background: '#101010')).look;
      expect(dark.text, const Color(0xFFFFFFFF));
      final light = _story(story: const HintStory(background: '#FAFAFA')).look;
      expect(light.text, const Color(0xFF2C2C2C));
    });

    test('bad colors fall back to the default look', () {
      final story = _story(
        story: const HintStory(color: 'red', background: '#12345'),
      );
      expect(story.look, StoryLook.forId(story.id));
    });
  });

  group('text fit', () {
    // The test font draws every letter as a square as wide as the size.
    const style = TextStyle(fontFamily: 'FlutterTest');
    StoryTextFit fit(String text, {double width = 343, double height = 500}) =>
        fitStoryText(
          text,
          style: style,
          box: Size(width, height),
          direction: TextDirection.ltr,
          min: 14,
          max: 50,
        );

    test('a slogan gets the biggest size, tight lines', () {
      expect(fit('Go!'), (size: 50.0, height: 1.05));
    });

    test('the longer the translation, the smaller the text', () {
      final en = fit('Use Split tunnel for sites that work better without it.');
      final ru = fit(
        'Используй раздельное туннелирование для сайтов, которые без него '
        'работают лучше.',
      );
      expect(en.size, lessThan(50));
      expect(ru.size, lessThan(en.size));
      expect(ru.height, greaterThan(1.05));
    });

    test('never breaks a word', () {
      // "Unbreakable" is 11 letters: at most 343 / 11 wide.
      expect(fit('Unbreakable').size, lessThanOrEqualTo(343 / 11));
      expect(fit('Unbreakable').size, greaterThan(343 / 11 - 0.5));
    });

    test('line height eases from 1.05 at 50 to 1.3 at 30', () {
      expect(storyLineHeightFor(60), 1.05);
      expect(storyLineHeightFor(40), closeTo(1.175, 1e-9));
      expect(storyLineHeightFor(20), 1.3);
    });
  });

  group('mute', () {
    const tutorials = HintTopic(id: 'tutorials', name: 'Tutorials');
    final stories = [
      _story(id: 'a', topic: tutorials),
      _story(id: 'b'),
      _story(id: 'c', topic: tutorials),
      _story(id: 'd'),
    ];

    test('a topic goes whole; play goes on with the next story', () {
      final (:left, :next) = storiesAfterMute(stories, 2);
      expect(left.map((s) => s.id), ['b', 'd']);
      expect(left[next].id, 'd');
    });

    test('a story without a topic goes alone', () {
      final (:left, :next) = storiesAfterMute(stories, 1);
      expect(left.map((s) => s.id), ['a', 'c', 'd']);
      expect(left[next].id, 'c');
    });
  });
}
