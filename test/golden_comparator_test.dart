// What the golden tests take for noise, and what for a change. The pictures
// are drawn without letters, so this runs on every system.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goldens/golden_comparator.dart';

const _phone = Size(393, 852);
const _dark = Color(0xFF0B1C1B);

/// [color] with every channel [by] lighter.
Color _lighter(Color color, int by) =>
    Color(color.toARGB32() + (by << 16) + (by << 8) + by);

/// A dark page with whatever [draw] puts on it, as PNG.
Future<Uint8List> _page(
  void Function(Canvas canvas) draw, {
  Color color = _dark,
  Size size = _phone,
}) async {
  final recorder = PictureRecorder();
  draw(Canvas(recorder)..drawColor(color, BlendMode.src));
  final image = await recorder.endRecording().toImage(
    size.width.toInt(),
    size.height.toInt(),
  );
  final png = await image.toByteData(format: ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}

void _box(Canvas canvas, Rect rect, Color color) => canvas.drawRect(
  rect,
  Paint()
    ..color = color
    ..isAntiAlias = false,
);

/// [count] single pixels, spread over the page like the edges of letters.
void _edges(Canvas canvas, int count, Color color) {
  for (var i = 0; i < count; i++) {
    final at = Offset(20.0 + (i % 58) * 6, 100.0 + (i ~/ 58) * 4);
    _box(canvas, at & const Size(1, 1), color);
  }
}

void main() {
  late Directory folder;
  late GoldenComparator comparator;
  final golden = Uri.parse('page.png');

  setUp(() {
    folder = Directory.systemTemp.createTempSync('goldens');
    comparator = GoldenComparator(folder.uri.resolve('page_test.dart'));
  });
  tearDown(() => folder.deleteSync(recursive: true));

  /// Whether [now] passes for a golden that shows [before].
  Future<bool> passes(Uint8List before, Uint8List now) async {
    await comparator.update(golden, before);
    try {
      return await comparator.compare(now, golden);
    } on FlutterError {
      return false;
    }
  }

  void icon(Canvas canvas) => _box(
    canvas,
    const Rect.fromLTWH(40, 40, 12, 12),
    const Color(0xFFFFFFFF),
  );

  test('edges smoothed another way pass', () async {
    final before = await _page(icon);
    expect(await passes(before, await _page(icon)), isTrue);
    final smoothed = await _page((canvas) {
      icon(canvas);
      _edges(canvas, 800, _lighter(_dark, 4));
    });
    expect(await passes(before, smoothed), isTrue);
    expect(folder.listSync(), hasLength(1), reason: 'no failure pictures');
  });

  test('a small icon that is gone, or has moved, fails', () async {
    final before = await _page(icon);
    expect(await passes(before, await _page((_) {})), isFalse);
    void moved(Canvas canvas) {
      canvas.translate(2, 0);
      icon(canvas);
    }

    expect(await passes(before, await _page(moved)), isFalse);
  });

  test('another color fails, however close, on the whole page', () async {
    final before = await _page(icon);
    final lighter = await _page(icon, color: _lighter(_dark, 1));
    expect(await passes(before, lighter), isFalse);
  });

  test('a page of another size fails', () async {
    final before = await _page(icon);
    final taller = await _page(icon, size: const Size(393, 853));
    expect(await passes(before, taller), isFalse);
  });

  test('a failure says by how much, and leaves pictures of it', () async {
    await comparator.update(golden, await _page(icon));
    final gone = await _page((_) {});
    await expectLater(
      comparator.compare(gone, golden),
      throwsA(
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          contains('add up to 138 whole pixels, of 40 allowed'),
        ),
      ),
    );
    final failures = Directory.fromUri(folder.uri.resolve('failures/'));
    expect(failures.listSync(), isNotEmpty);
  });
}
