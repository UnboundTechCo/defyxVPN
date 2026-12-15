import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/core/telemetry/crash/go_crash.dart';

/// Where a Go panic starts in [output], or -1 when there is none.
int goPanicStart(String output) =>
    output.indexOf(RegExp(r'^(panic|fatal error): ', multiLine: true));

/// The tunnel process's last output lines (its stderr carries a Go panic),
/// for the report when it ends without being asked to.
class TunnelOutputLog {
  TunnelOutputLog({this.maxLines = 60});

  final int maxLines;
  final List<String> _lines = <String>[];

  String get text => _lines.join('\n');

  void remember(String text) {
    _lines.addAll(text.split('\n'));
    final int extra = _lines.length - maxLines;
    if (extra > 0) _lines.removeRange(0, extra);
  }

  // The tunnel process runs the core outside the app, so its crashes reach
  // neither the app's error handlers nor the core's crash log: what is left
  // is the link dropping, and the process's last words.
  void reportUnexpectedEnd() {
    final String output = text;
    const String reason = 'The tunnel process ended unexpectedly';
    DesktopErrorLogger().logError(
      reason,
      output.isEmpty ? 'no output' : output,
    );

    final int panic = goPanicStart(output);
    final GoTrace? trace = panic >= 0
        ? GoTrace.parse(output.substring(panic))
        : null;
    CrashReportingService().recordError(
      trace != null ? GoCrash(trace.summary) : StateError(reason),
      trace?.stackTrace ?? StackTrace.current,
      reason: reason,
      fatal: true,
    );
  }
}
