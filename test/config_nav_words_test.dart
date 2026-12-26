// The words over the config navigator's track: the thumb stops under CONFIG
// for the next config, in Persian too, whose words are shorter.
import 'dart:async';

import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_slider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/config_nav_harness.dart';

/// Where [word] is drawn, inside the text that holds it.
Rect _rectOf(WidgetTester tester, String word) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.textContaining(word, findRichText: true).last,
  );
  final at = paragraph.text.toPlainText().indexOf(word);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: at, extentOffset: at + word.length),
  );
  final box = boxes
      .map((box) => box.toRect())
      .reduce((a, b) => a.expandToInclude(b));
  return MatrixUtils.transformRect(paragraph.getTransformTo(null), box);
}

void main() {
  for (final (language, config, group) in [
    ('en', 'CONFIG', 'GROUP'),
    ('fa', 'کانفیگ', 'گروه'),
  ]) {
    testWidgets('the thumb stops under the word for config, $language', (
      tester,
    ) async {
      await loadAppFonts();
      useAppFontFor(language);
      configNavPhone(tester);
      await tester.pumpWidget(
        configNavHost(
          canGoBack: true,
          onMove: (_) => Completer<bool>().future,
          locale: Locale(language),
        ),
      );
      final track = tester.getRect(find.byType(ConfigNavSlider));
      expect(_rectOf(tester, group).right, closeTo(track.right, 1));

      await configNavSlide(tester, 0.5 - ConfigNavStops.home);
      final thumb = tester.getRect(configNavThumb);
      final word = _rectOf(tester, config);
      expect(word.left, greaterThan(thumb.left));
      expect(word.right, lessThan(thumb.right));
    });
  }
}
