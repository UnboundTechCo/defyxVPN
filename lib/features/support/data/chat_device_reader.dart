import 'dart:io';

import 'package:defyx_vpn/core/telemetry/analytics/desktop_analytics_payload.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// This device for the support chat. A part that can't be read is left out:
/// the chat works without it.
Future<ChatDevice> readChatDevice() async => ChatDevice(
  platform: Platform.operatingSystem,
  osVersion: await _orNull(_osVersion),
  appVersion: await _orNull(
    () async => (await PackageInfo.fromPlatform()).version,
  ),
);

Future<String?> _osVersion() async {
  final info = DeviceInfoPlugin();
  if (Platform.isAndroid) return (await info.androidInfo).version.release;
  if (Platform.isIOS) return (await info.iosInfo).systemVersion;
  if (Platform.isMacOS) {
    final mac = await info.macOsInfo;
    return '${mac.majorVersion}.${mac.minorVersion}.${mac.patchVersion}';
  }
  if (Platform.isLinux) return (await info.linuxInfo).versionId;
  // Windows: "10.0.26100" from `"Windows 11 Pro" 10.0 (Build 26100)`.
  return DesktopAnalyticsPayload.osVersion(Platform.operatingSystemVersion);
}

Future<String?> _orNull(Future<String?> Function() read) async {
  try {
    return await read().timeout(const Duration(seconds: 3));
  } catch (_) {
    return null;
  }
}
