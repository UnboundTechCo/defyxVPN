import 'dart:async';
import 'dart:collection';

import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';

/// Hands the core's progress messages to [_handle] one at a time, in order,
/// so a message's work (closing a tunnel, say) is done before the next one
/// acts. Every message but the core's Firebase data goes to the log first.
class VpnUpdateQueue {
  VpnUpdateQueue(this._log, this._crashReporting, this._handle);

  final Log _log;
  final CrashReportingService _crashReporting;
  final Future<void> Function(String msg) _handle;
  final _pending = ListQueue<String>();
  bool _handling = false;

  /// How long one message may take before the queue moves on.
  static const timeout = Duration(seconds: 60);

  void add(String msg) {
    if (!msg.startsWith("Data: Firebase ")) {
      _log.addLog(msg);
    }
    if (!msg.startsWith("Data: ") && !msg.contains("VPN Service Destroyed")) {
      return;
    }
    _pending.add(msg);
    if (!_handling) unawaited(_drain());
  }

  Future<void> _drain() async {
    _handling = true;
    try {
      while (_pending.isNotEmpty) {
        final msg = _pending.removeFirst();
        await _handle(msg)
            .catchError((Object e, StackTrace s) => _onFailed(e, s))
            .timeout(
              timeout,
              onTimeout: () => _log.addLog(
                '[WARN] Still handling "$msg" after '
                '${timeout.inSeconds}s, moving on',
              ),
            );
      }
    } finally {
      _handling = false;
    }
  }

  void _onFailed(Object error, StackTrace stack) {
    _log.addLog(
      '[ERROR] Core message not handled: ${'$error'.split('\n').first}',
    );
    _crashReporting.recordError(
      error,
      stack,
      reason: 'Core message handling failed',
    );
  }
}
