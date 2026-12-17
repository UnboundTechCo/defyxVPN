// The story viewer with pictures, videos and topics: it waits for media,
// falls back to the text when media can't load, and the bell stops a
// whole topic after asking by its name.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/data/models/hint_story.dart';
import 'package:defyx_vpn/features/stories/application/story_media_loader.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_video.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/story_fixtures.dart';

const _image = 'https://cdn.example/robot.webp';
const _video = 'https://cdn.example/robot.mp4';
const _tutorials = HintTopic(
  id: 'tutorials',
  name: 'Tutorials',
  translate: {'fa': 'آموزش'},
);

Story _story(String text, {HintStory? story, HintTopic? topic}) =>
    Story(Hint(message: text, campaign: text, story: story, topic: topic));

Future<void> _pump(
  WidgetTester tester,
  List<Story> stories, {
  FakeSecureStorage? storage,
  FakeStoryMedia? media,
  bool video = true,
  RecordedTipEvents? events,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    storyViewerHost(
      stories: stories,
      storage: storage ?? FakeSecureStorage(),
      events: events?.events,
      overrides: [
        storyMediaProvider.overrideWithValue(media ?? FakeStoryMedia()),
        storyVideoSupportedProvider.overrideWithValue(video),
      ],
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('a picture that cannot load shows the text and plays on', (
    tester,
  ) async {
    final picture = _story('Robot', story: const HintStory(image: _image));
    final next = _story('Next');
    await _pump(tester, [picture, next]);
    await tester.pump();
    expect(find.text('Robot'), findsOneWidget);

    await tester.pump(picture.duration + const Duration(milliseconds: 50));
    await tester.pump();
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('waits while the picture loads; a tap still skips', (
    tester,
  ) async {
    final picture = _story('Robot', story: const HintStory(image: _image));
    await _pump(tester, [
      picture,
      _story('Next'),
    ], media: FakeStoryMedia(stalled: {_image}));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tapAt(const Offset(300, 400));
    await tester.pump();
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('without video on this platform, loads the picture instead', (
    tester,
  ) async {
    final media = FakeStoryMedia();
    await _pump(
      tester,
      [
        _story(
          'Clip',
          story: const HintStory(video: _video, image: _image),
        ),
      ],
      media: media,
      video: false,
    );
    expect(media.asked, [_image]);
  });

  testWidgets('loads the next story while this one plays', (tester) async {
    final media = FakeStoryMedia();
    await _pump(tester, [
      _story('First'),
      _story('Clip', story: const HintStory(video: _video)),
    ], media: media);
    expect(media.asked, [_video]);
  });

  testWidgets('the bell asks by topic name and stops the whole topic', (
    tester,
  ) async {
    final storage = FakeSecureStorage();
    final events = RecordedTipEvents();
    await _pump(
      tester,
      [
        _story('Lesson 1', topic: _tutorials),
        _story('Other'),
        _story('Lesson 2', topic: _tutorials),
      ],
      storage: storage,
      events: events,
    );
    await tester.tap(find.bySemanticsLabel("Don't show again"));
    await tester.pump();
    expect(
      find.text(
        'Would you like to stop receiving stories from the Tutorials topic?',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('YES!'));
    await tester.pump();
    expect(events.names, contains('tip_muted'));
    expect(
      storage.values[storyMarksKey],
      contains('"mutedTopics":["tutorials"]'),
    );
    expect(find.text('Other'), findsOneWidget);

    // Lesson 2 is gone from the queue too: "Other" is the last story now.
    await tester.tapAt(const Offset(300, 400));
    await tester.pump();
    expect(find.text('Lesson 2'), findsNothing);
  });
}
