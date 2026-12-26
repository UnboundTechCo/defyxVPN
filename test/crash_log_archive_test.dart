// Crashes of earlier runs stay on the device for the user to read: each
// once, the newest ten of the last 30 days, and none once cleared.
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late CrashLogArchive archive;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('crash_archive_test');
    archive = CrashLogArchive()..useCacheDir(dir.path);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  File crashFile(String text) =>
      File('${dir.path}/input.pending')..writeAsStringSync(text);

  Future<void> keep(
    String text, {
    String? id,
    CrashLogKind? kind,
    DateTime? at,
  }) => archive.keep(
    crashFile(text),
    id: id ?? 'a' * 32,
    kind: kind ?? CrashLogKind.core,
    at: at ?? DateTime.now(),
  );

  test('a crash is kept once, with what crashed and when', () async {
    final at = DateTime(2026, 12, 26, 10, 12);
    await keep('panic: boom\n\ngoroutine 1 [running]:', at: at);
    await keep('panic: boom\n\ngoroutine 1 [running]:', at: at);

    final crashes = await archive.crashes();
    expect(crashes, hasLength(1));
    expect(crashes.single.kind, CrashLogKind.core);
    expect(crashes.single.at, at);
    expect(crashes.single.text, startsWith('panic: boom'));
  });

  test('a recovered panic is kept as its stack', () async {
    final report = jsonEncode({
      'stackTrace': 'goroutine 7 [running]:\nmain.f()',
      'source': 'tunnel',
    });
    await keep(report, kind: CrashLogKind.recovered);

    final crash = (await archive.crashes()).single;
    expect(crash.kind, CrashLogKind.recovered);
    expect(crash.text, 'goroutine 7 [running]:\nmain.f()');
  });

  test('the newest ten of the last 30 days stay, newest first', () async {
    final now = DateTime.now();
    await keep(
      'too old',
      id: 'f' * 32,
      at: now.subtract(const Duration(days: 31)),
    );
    for (var i = 0; i < 12; i++) {
      await keep(
        'crash $i',
        id: i.toRadixString(16).padLeft(32, '0'),
        at: now.subtract(Duration(hours: i)),
      );
    }

    final texts = [for (final crash in await archive.crashes()) crash.text];
    expect(texts, [for (var i = 0; i < 10; i++) 'crash $i']);
  });

  test('clear deletes every kept crash', () async {
    await keep('panic: boom');
    await archive.clear();
    expect(await archive.crashes(), isEmpty);
  });

  test('nothing is kept without a cache directory', () async {
    final source = crashFile('panic: boom');
    final unset = CrashLogArchive();
    await unset.keep(
      source,
      id: 'a' * 32,
      kind: CrashLogKind.core,
      at: DateTime.now(),
    );
    expect(await unset.crashes(), isEmpty);
    expect(Directory('${dir.path}/crash-logs').existsSync(), isFalse);
  });

  test('an empty crash file keeps nothing', () async {
    await keep('  \n');
    expect(await archive.crashes(), isEmpty);
  });
}
