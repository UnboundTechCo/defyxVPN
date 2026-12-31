import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How the app fills a desktop window larger than the one it opens in: as
/// that window, scaled up evenly, in a column down the middle. Its layout is
/// a phone's, which stretched sideways would no longer look as designed.
abstract final class DesktopFit {
  /// The window the app opens in, also the least it can be made (the
  /// Windows and Linux runners' 400×700).
  static const Size window = Size(400, 700);

  /// The most the layout is scaled up: on a large screen it stays at a
  /// comfortable size, and the animations' drawing work stays bounded.
  static const double maxScale = 1.5;

  /// The phone the layout is designed on.
  static const Size design = Size(393, 852);

  /// Whether the app runs in a desktop window.
  static bool get applies =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.windows ||
        TargetPlatform.linux ||
        TargetPlatform.macOS => true,
        _ => false,
      };

  /// How much larger than [window] the layout is drawn in a window of
  /// [size]: as much as both sides allow, from 1 to [maxScale].
  static double scale(Size size) => math
      .min(size.width / window.width, size.height / window.height)
      .clamp(1.0, maxScale);

  /// How wide the app's column is in a window of [size]: the whole window
  /// up to [window]'s width, scaled. Narrower than the window, it is whole
  /// pixels at [pixelRatio], with as many on each side: what is drawn in it
  /// and beside it then meets without a seam.
  static double columnWidth(Size size, {double pixelRatio = 1}) {
    final width = window.width * scale(size);
    if (width >= size.width) return size.width;
    final windowPixels = (size.width * pixelRatio).round();
    var pixels = (width * pixelRatio).round();
    if ((windowPixels - pixels).isOdd) pixels -= 1;
    return pixels / pixelRatio;
  }

  /// The ScreenUtil design size for a window of [size]. ScreenUtil measures
  /// the whole window, so the design widens with the space beside the
  /// column, and the column is drawn as the phone [design] is. Up to
  /// [window]'s width that is [design] itself, as before windows could grow.
  static Size designSize(Size size, {double pixelRatio = 1}) {
    final column = columnWidth(size, pixelRatio: pixelRatio);
    if (column <= 0) return design;
    return Size(design.width * size.width / column, design.height);
  }
}
