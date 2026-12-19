import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_link.dart';
import 'package:path_provider/path_provider.dart';

/// Writes [session] where the elevated tunnel process can read it, readable
/// by its owner only.
Future<File> writeTunnelSession(TunnelSession session) async {
  final Directory directory = await getApplicationSupportDirectory();
  await directory.create(recursive: true);
  final File file = File(
    '${directory.path}${Platform.pathSeparator}tunnel-session.json',
  );
  await file.writeAsString(jsonEncode(session.toJson()), flush: true);
  if (!Platform.isWindows) {
    await Process.run('chmod', <String>['600', file.path]);
  }
  return file;
}

/// Deletes [file], ignoring a file that is already gone.
Future<void> deleteTunnelSession(File? file) async {
  try {
    await file?.delete();
  } catch (_) {}
}
