import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_firebase_project.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_firestore.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the anonymous crash-intake session's refresh token is kept.
const desktopCrashCredentials = FlutterSecureStorage(
  wOptions: WindowsOptions(useBackwardCompatibility: false),
);

/// A Firestore session for [project] whose refresh token lives in
/// [desktopCrashCredentials]. A new token is saved through [onDisk], and only
/// while [isCurrent] still holds for the session.
DesktopCrashFirestore createCrashTransport(
  DesktopCrashFirebaseProject project, {
  required Future<void> Function(Future<void> Function()) onDisk,
  required bool Function(DesktopCrashFirestore) isCurrent,
}) {
  final key = project.refreshStorageKey;
  late final DesktopCrashFirestore transport;
  transport = DesktopCrashFirestore(
    project: project,
    loadRefreshToken: () async {
      try {
        return await desktopCrashCredentials.read(key: key);
      } catch (_) {
        // A desktop session may run without an unlocked keyring.
        return null;
      }
    },
    saveRefreshToken: (token) => onDisk(() async {
      if (isCurrent(transport)) {
        await desktopCrashCredentials.write(key: key, value: token);
      }
    }),
  );
  return transport;
}

/// Forgets the stored refresh token under [key].
Future<void> deleteCrashCredentials(String key) async {
  try {
    await desktopCrashCredentials.delete(key: key);
  } catch (_) {
    AppLog.error('Could not clear the desktop crash credentials');
  }
}
