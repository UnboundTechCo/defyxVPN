import 'dart:io';

import 'package:path_provider/path_provider.dart';

final _validFile = RegExp(r'^[a-f0-9]{32}\.json$');

/// Where Windows and Linux crash reports wait for delivery.
Future<Directory> crashQueueDirectory() async {
  final support = await getApplicationSupportDirectory();
  return Directory.fromUri(support.uri.resolve('desktop-crashes/'));
}

/// The queued reports in [directory], newest first.
Future<List<File>> pendingCrashReports(Directory directory) async {
  final files = <({File file, DateTime modified})>[];
  await for (final entry in directory.list(followLinks: false)) {
    if (entry is File && _validFile.hasMatch(entry.uri.pathSegments.last)) {
      try {
        files.add((file: entry, modified: await entry.lastModified()));
      } on FileSystemException {
        // A concurrent flush may have already acknowledged it.
      }
    }
  }
  files.sort((a, b) => b.modified.compareTo(a.modified));
  return files.map((item) => item.file).toList();
}
