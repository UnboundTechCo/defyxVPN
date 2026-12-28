// Golden: the story viewer as Figma "Story#3–#5" draws it — the three
// looks, the "don't show similar stories?" toast, and Persian, where the bars and
// buttons stay in place and only the text turns right-to-left.
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/story_viewer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_fonts.dart';
import '../helpers/story_fixtures.dart';
import 'golden_harness.dart';

const _longText =
    'Despite some improvement over the past 48 hours, connectivity '
    'disruptions, high latency, and signs of extensive internet filtering '
    'persist across Iran. Over the past week, a third of connections were '
    'reset.';

const _faTip =
    'اگه یه سایت بدون VPN بهتر کار می‌کنه، توی Split tunnel گزینهٔ '
    'Exclude selected رو بزن و دامنه‌ش رو توی زبانهٔ Addresses اضافه کن.';

void main() {
  final cases = [
    (
      'tip',
      'en',
      storyWithLook(
        StoryLook.yellow,
        splitTunnelTip,
        url: 'https://defyxvpn.com',
      ),
      false,
    ),
    (
      'slogan',
      'en',
      storyWithLook(StoryLook.grey, 'Safer. More private.\n\nDefyx!'),
      false,
    ),
    ('long', 'en', storyWithLook(StoryLook.light, _longText), false),
    ('report', 'en', storyWithLook(StoryLook.light, internetReport), false),
    (
      'mute_question',
      'en',
      storyWithLook(StoryLook.yellow, splitTunnelTip),
      true,
    ),
    (
      'tip_fa',
      'fa',
      storyWithLook(StoryLook.yellow, _faTip, url: 'https://defyxvpn.com'),
      false,
    ),
    ('mute_question_fa', 'fa', storyWithLook(StoryLook.light, _faTip), true),
  ];
  for (final (name, language, story, asking) in cases) {
    testWidgets('story $name', (tester) async {
      await loadAppFonts();
      useAppFontFor(language);
      tester.view.physicalSize = GoldenDevice.phone.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        storyViewerHost(
          stories: [story, story, story],
          storage: storageWithPauseLearned(),
          language: language,
          start: 1,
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
