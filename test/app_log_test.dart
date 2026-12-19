import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> printed;
  late DebugPrintCallback original;

  setUp(() {
    printed = [];
    original = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
  });

  tearDown(() {
    debugPrint = original;
    AppLog.minLevel = LogLevel.debug;
  });

  test('each level prints through debugPrint, tagged from warning up', () {
    AppLog.debug('tracing');
    AppLog.info('started');
    AppLog.warning('retrying');
    AppLog.error('failed');
    expect(printed, [
      'tracing',
      'started',
      '[WARNING] retrying',
      '[ERROR] failed',
    ]);
  });

  test('an error prints its stack trace after the message', () {
    AppLog.error('failed', StackTrace.fromString('#0 main (a.dart:1)'));
    expect(printed.first, '[ERROR] failed');
    expect(printed.skip(1).join('\n'), contains('a.dart:1'));
  });

  test('lines below minLevel are dropped, with their stack', () {
    AppLog.minLevel = LogLevel.warning;
    AppLog.debug('tracing');
    AppLog.info('started');
    AppLog.warning('retrying');
    expect(printed, ['[WARNING] retrying']);

    AppLog.minLevel = LogLevel.error;
    printed.clear();
    AppLog.warning('retrying');
    AppLog.error('failed', StackTrace.current);
    expect(printed.first, '[ERROR] failed');
  });

  test('a silenced debugPrint, as in release builds, prints nothing', () {
    debugPrint = (message, {wrapWidth}) {};
    AppLog.error('failed', StackTrace.current);
    expect(printed, isEmpty);
  });

  test('nothing goes into the log screen', () {
    final before = Log().position;
    AppLog.error('failed');
    expect(Log().position, before);
  });
}
