import 'package:defyx_vpn/app/desktop/desktop_fit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// ScreenUtil's width and height scales in a window of [size], as the app
/// sets it up (split screen mode: at least 700 high).
(double, double) _scales(Size size) {
  final design = DesktopFit.designSize(size);
  final height = size.height < 700 ? 700.0 : size.height;
  return (size.width / design.width, height / design.height);
}

void main() {
  // Windows' client area (400×700 with the frame), Linux's and macOS's.
  for (final size in const [Size(384, 661), Size(400, 700), Size(393, 740)]) {
    test('the window the app opens in, $size, is drawn as before', () {
      expect(DesktopFit.scale(size), 1);
      expect(DesktopFit.columnWidth(size), size.width);
      expect(DesktopFit.designSize(size), const Size(393, 852));
    });
  }

  test('a wider window keeps the column, at its width scale', () {
    const size = Size(1000, 661);

    expect(DesktopFit.scale(size), 1);
    expect(DesktopFit.columnWidth(size), 400);
    expect(_scales(size).$1, closeTo(400 / 393, 1e-9));
  });

  test('a taller window is drawn as a taller phone', () {
    const size = Size(400, 1000);

    expect(DesktopFit.scale(size), 1);
    expect(DesktopFit.columnWidth(size), 400);
    expect(DesktopFit.designSize(size), const Size(393, 852));
  });

  test('a maximized window scales width and height evenly', () {
    // 1080p at 100 %, below the title bar and above the taskbar.
    const size = Size(1920, 1017);
    final scale = DesktopFit.scale(size);
    final (width, height) = _scales(size);

    expect(scale, closeTo(1017 / 700, 1e-9));
    // 400 × scale is 581.1: to whole pixels, as many on each side.
    expect(DesktopFit.columnWidth(size), 580);
    // Each grows from the default window's (400 / 393, 700 / 852) by it,
    // the width to within a pixel.
    expect(width, closeTo(400 / 393 * scale, 1.5 / 393));
    expect(height, closeTo(700 / 852 * scale, 1e-9));
  });

  test('the column\'s edges fall on whole pixels', () {
    for (final ratio in const [1.0, 1.25, 1.5, 1.75, 2.0]) {
      for (final pixels in const [Size(1366, 768), Size(1920, 1040)]) {
        final size = pixels / ratio;
        final column = DesktopFit.columnWidth(size, pixelRatio: ratio) * ratio;
        final sides = pixels.width - column;

        expect(column, closeTo(column.roundToDouble(), 1e-6), reason: '$size');
        expect(sides.round().isEven, isTrue, reason: '$size at $ratio');
        expect(sides, greaterThan(0), reason: '$size at $ratio');
      }
    }
  });

  test('scales up to 1.5 at most', () {
    const size = Size(2560, 1377);

    expect(DesktopFit.scale(size), DesktopFit.maxScale);
    expect(DesktopFit.columnWidth(size), 600);
    expect(_scales(size).$1, closeTo(600 / 393, 1e-9));
  });

  test('an empty window keeps the phone design', () {
    expect(DesktopFit.designSize(Size.zero), DesktopFit.design);
  });

  test('applies on Windows, Linux and macOS', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const desktops = {
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    };
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(
        DesktopFit.applies,
        desktops.contains(platform),
        reason: platform.name,
      );
    }
  });
}
