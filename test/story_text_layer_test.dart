import 'package:defyx_vpn/features/stories/domain/story_look.dart';
import 'package:defyx_vpn/features/stories/domain/story_text_fit.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/story_fixtures.dart';

void main() {
  group('size by length', () {
    test('a short slogan is 50, a tip 30, a long text 22', () {
      expect(storyTextSizeFor('Safer. More private.\n\nDefyx!'), 50);
      expect(storyTextSizeFor(splitTunnelTip), closeTo(30, 1));
      expect(storyTextSizeFor('word ' * 80), 22);
    });

    test('the longer the text, the smaller, without jumps', () {
      var previous = storyTextSizeFor('word');
      for (var words = 2; words < 60; words++) {
        final size = storyTextSizeFor('word ' * words);
        expect(size, lessThanOrEqualTo(previous));
        expect(previous - size, lessThan(2));
        previous = size;
      }
    });

    test('spaces and line breaks do not count', () {
      expect(storyTextSizeFor('a b c'), storyTextSizeFor('a\n\nb   c'));
    });
  });

  group('safe area', () {
    Future<Rect> textBox(WidgetTester tester, String text) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            home: StoryTextLayer(story: storyWithLook(StoryLook.light, text)),
          ),
        ),
      );
      return tester.getRect(find.text(text));
    }

    testWidgets('the text keeps clear of the buttons over a home bar', (
      tester,
    ) async {
      final box = await textBox(tester, 'word ' * 120);
      // The buttons: 55 above the 34 home bar, 66 tall.
      const buttonsTop = 852 - 34 - 55 - 66;
      expect(box.bottom, lessThanOrEqualTo(buttonsTop - 30 + 0.5));
      expect(box.top, greaterThanOrEqualTo(59 + 78 - 0.5));
    });

    testWidgets('a short slogan stays big', (tester) async {
      await textBox(tester, 'Defyx!');
      final style = tester.widget<Text>(find.text('Defyx!')).style!;
      expect(style.fontSize, closeTo(50, 0.5));
    });
  });
}
