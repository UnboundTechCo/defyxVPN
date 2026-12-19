import 'dart:math';

import 'package:flutter/services.dart';

final _coreTag = RegExp(r'^tag=(r\d{1,5}\.\d{1,5}\.\d{1,5})$', multiLine: true);

/// A new crash report id: 32 random hex digits.
String newCrashReportId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// The DXcore release this build bundles, from `.github/dxcore.lock`.
Future<String?> readCoreVersion() async {
  try {
    final lock = await rootBundle.loadString('.github/dxcore.lock');
    return _coreTag.firstMatch(lock)?[1];
  } catch (_) {
    return null;
  }
}
