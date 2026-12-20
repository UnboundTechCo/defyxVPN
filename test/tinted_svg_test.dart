import 'dart:ui' as ui;

import 'package:defyx_vpn/shared/widgets/tinted_svg.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const _icon = 'assets/icons/nav_speed.svg';

/// [_icon] drawn 3× as RGBA bytes: tinted by [mapper] as it is read, or
/// under [filter] in a layer.
Future<List<int>> _pixels({ColorMapper? mapper, ColorFilter? filter}) async {
  final info = await vg.loadPicture(
    SvgAssetLoader(_icon, colorMapper: mapper),
    null,
  );
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(3);
  if (filter != null) canvas.saveLayer(null, Paint()..colorFilter = filter);
  canvas.drawPicture(info.picture);
  if (filter != null) canvas.restore();
  final image = await recorder.endRecording().toImage(
    (info.size.width * 3).ceil(),
    (info.size.height * 3).ceil(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return bytes!.buffer.asUint8List();
}

void main() {
  test('a tint takes the colour and keeps each part\'s transparency', () {
    const tint = SvgTint(Color(0xFF336699));
    final mapped = tint.substitute(
      null,
      'path',
      'stroke',
      const Color(0x80FFFFFF),
    );
    expect(mapped.r, closeTo(0x33 / 255, 1e-6));
    expect(mapped.g, closeTo(0x66 / 255, 1e-6));
    expect(mapped.b, closeTo(0x99 / 255, 1e-6));
    expect(mapped.a, closeTo(0x80 / 255, 1e-6));
  });

  test('equal tints are equal, so they share one cached picture', () {
    expect(const SvgTint(Color(0xFF9A9999)), const SvgTint(Color(0xFF9A9999)));
    expect(
      const SvgTint(Color(0xFF9A9999)).hashCode,
      const SvgTint(Color(0xFF9A9999)).hashCode,
    );
    expect(
      const SvgTint(Color(0xFF9A9999)),
      isNot(const SvgTint(Color(0xFFFFFFFF))),
    );
  });

  testWidgets('draws what a srcIn colour filter drew, without the layer', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final color in const [Color(0xFFFFFFFF), Color(0xFF9A9999)]) {
        final tinted = await _pixels(mapper: SvgTint(color));
        final filtered = await _pixels(
          filter: ColorFilter.mode(color, BlendMode.srcIn),
        );
        expect(tinted.length, filtered.length);
        for (var i = 0; i < tinted.length; i++) {
          // Rounding apart, the same.
          expect((tinted[i] - filtered[i]).abs(), lessThanOrEqualTo(1));
        }
      }
    });
  });

  testWidgets('TintedSvg shows the asset with its tint', (tester) async {
    await tester.pumpWidget(
      const TintedSvg(_icon, color: Color(0xFF9A9999), width: 20, height: 20),
    );
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(picture.colorFilter, isNull);
    final loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.assetName, _icon);
    expect(loader.colorMapper, const SvgTint(Color(0xFF9A9999)));
  });
}
