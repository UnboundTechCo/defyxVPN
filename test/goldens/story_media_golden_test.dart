// Golden: a picture story as Figma "Story#1" draws it (bars, ✕, bell and
// heart over the picture), a text story in the tip's own colors, and the
// bell's question by topic name (Story#2) in English and Persian.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/data/models/hint_story.dart';
import 'package:defyx_vpn/features/stories/application/story_media_loader.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/story_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_fonts.dart';
import '../helpers/fake_secure_storage.dart';
import '../helpers/story_fixtures.dart';
import 'golden_harness.dart';

const _picture = 'https://cdn.example/robot.png';
const _tutorials = HintTopic(
  id: 'tutorials',
  name: 'Tutorials',
  translate: {'fa': 'آموزش'},
);

/// A stand-in picture: green with a yellow sun, as in Story#1.
Future<File> _pictureFile() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawColor(const Color(0xFF1E6B5C), BlendMode.src)
    ..drawCircle(
      const Offset(380, 640),
      120,
      Paint()..color = const Color(0xFFE8B93A),
    );
  final image = await recorder.endRecording().toImage(393, 852);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  final folder = await Directory.systemTemp.createTemp('story_golden');
  return File('${folder.path}/robot.png')
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

Story _story(String text, {HintStory? story, HintTopic? topic}) =>
    Story(Hint(message: text, campaign: text, story: story, topic: topic));

void main() {
  final cases = [
    (
      'picture',
      'en',
      _story('A robot', story: const HintStory(image: _picture)),
      false,
    ),
    (
      'own_colors',
      'en',
      _story(
        'Safer. More private.',
        story: const HintStory(color: '#00ED88', background: '#1B1B1B'),
      ),
      false,
    ),
    (
      'topic_question',
      'en',
      _story('Lesson one: connect', topic: _tutorials),
      true,
    ),
    (
      'topic_question_fa',
      'fa',
      _story('درس اول: وصل شو', topic: _tutorials),
      true,
    ),
  ];
  for (final (name, language, story, asking) in cases) {
    testWidgets('story $name', (tester) async {
      await loadAppFonts();
      useAppFontFor(language);
      tester.view.physicalSize = GoldenDevice.phone.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final file = (await tester.runAsync(_pictureFile))!;
      await tester.pumpWidget(
        storyViewerHost(
          stories: [story, story, story],
          storage: FakeSecureStorage(),
          language: language,
          start: 1,
          overrides: [
            storyMediaProvider.overrideWithValue(
              FakeStoryMedia(files: {_picture: file}),
            ),
          ],
        ),
      );
      // Decoding needs real time: have the picture ready in the cache.
      await tester.runAsync(
        () => precacheImage(
          FileImage(file),
          tester.element(find.byType(StoryViewer)),
        ),
      );
      await loadAssets(tester);
      await tester.pump(const Duration(seconds: 3));
      if (asking) {
        await tester.tap(find.bySemanticsLabel(RegExp('Don|دیگه')));
        await tester.pump();
      }
      await expectLater(
        find.byType(StoryViewer),
        matchesGoldenFile(goldenFile('story_$name', GoldenDevice.phone)),
      );
    }, skip: goldenSkip != false);
  }
}
