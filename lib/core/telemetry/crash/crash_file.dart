import 'dart:io';
import 'package:flutter/foundation.dart';

/// Reads and deletes a crash file left by an earlier run, so it is reported
/// once. Null when there is none.
Future<String?> takeCrashFile(String cacheDir, String fileName) async {
  if (cacheDir.isEmpty) return null;
  final file = File('$cacheDir/$fileName');
  try {
    if (!await file.exists()) return null;
    final text = (await file.readAsString()).trim();
    await file.delete();
    return text.isEmpty ? null : text;
  } catch (e) {
    debugPrint('Failed to read $fileName: $e');
    return null;
  }
}
