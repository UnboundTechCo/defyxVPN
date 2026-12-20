import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// flutter_svg draws an SVG mask or filter through offscreen layers, again
/// on every frame anything on screen moves (the home screen's pulse never
/// stops). Figma exports them for effects a clip or a plain path gives:
/// convert them before adding the icon.
void main() {
  test('no SVG asset uses a mask or a filter', () {
    final offenders = [
      for (final file in Directory('assets').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.svg') &&
            RegExp(r'<(mask|filter)\b').hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty);
  });
}
