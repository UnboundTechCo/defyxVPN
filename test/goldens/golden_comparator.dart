import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Compares a golden by how much it differs, not by how many pixels do.
///
/// Another version of macOS smooths the edges of letters and shapes its own
/// way: hundreds of pixels change by a shade that nobody sees. An icon that
/// is gone changes fewer pixels, but completely.
class GoldenComparator extends LocalFileComparator {
  GoldenComparator(super.testFile);

  /// What the differences may add up to, in pixels that changed from black
  /// to white. macOS 26 and 27 are 13 apart at most.
  static const allowed = 40;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    try {
      if (result.passed) return true;
      final difference = await _difference(result);
      if (difference != null && difference <= allowed) return true;
      final error = await generateFailureOutput(result, golden, basedir);
      throw FlutterError(
        difference == null
            ? error
            : '$error\nThe differences add up to ${difference.ceil()} whole '
                  'pixels, of $allowed allowed.',
      );
    } finally {
      result.dispose();
    }
  }

  /// By how many whole pixels the two pictures of [result] differ; null when
  /// they are not of one size.
  static Future<double?> _difference(ComparisonResult result) async {
    final drawn = result.diffs?['testImage'];
    final expected = result.diffs?['masterImage'];
    if (drawn == null ||
        expected == null ||
        drawn.width != expected.width ||
        drawn.height != expected.height) {
      return null;
    }
    final a = await _pixels(drawn);
    final b = await _pixels(expected);
    var sum = 0;
    for (var pixel = 0; pixel < a.length; pixel += 4) {
      var most = 0;
      for (var i = pixel; i < pixel + 4; i++) {
        most = max(most, (a[i] - b[i]).abs());
      }
      sum += most;
    }
    return sum / 255;
  }

  /// The pixels of [image], four bytes each.
  static Future<Uint8List> _pixels(Image image) async =>
      (await image.toByteData())!.buffer.asUint8List();
}
