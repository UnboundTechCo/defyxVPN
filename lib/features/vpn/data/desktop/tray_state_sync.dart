import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

class DesktopTrayStateSync {
  @visibleForTesting
  static bool? platformOverride;

  static void sync(String status) {
    if (!(platformOverride ?? (Platform.isWindows || Platform.isLinux))) return;

    unawaited(
      VpnBridge().updateTrayState(status).catchError((Object error) {
        AppLog.error('Failed to update desktop tray state: $error');
      }),
    );
  }
}
