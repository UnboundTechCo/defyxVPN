import 'dart:convert';

/// The stack of a recovered Go panic report (JSON from the core), and
/// whether the packet tunnel sent it. Null when it isn't one.
({String stack, bool fromTunnel})? readPanicReport(String text) {
  try {
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic> || decoded['stackTrace'] is! String) {
      return null;
    }
    return (
      stack: decoded['stackTrace'] as String,
      fromTunnel: decoded['source'] == 'tunnel',
    );
  } on FormatException {
    return null;
  }
}

/// The issue title for a tunnel extension crash: its signal, when known.
String tunnelCrashSummary(String text) {
  final signal = RegExp(r'^(SIGTRAP|SIGILL|SIGABRT):').firstMatch(text)?[1];
  return signal == null
      ? 'Tunnel extension exception'
      : 'Tunnel extension exception ($signal)';
}

/// The frames of a tunnel crash dump worth sending.
Iterable<String> nativeTunnelFrames(String text) {
  // Keep image names, symbols, and addresses for dSYM symbolication. The
  // exception reason and arbitrary text in the dump stay on the device.
  final frame = RegExp(
    r'^\s*\d{1,3}\s+[\w.-]{1,80}\s+0x[0-9a-f]{6,16}\s+'
    r'[\w.$<>-]{1,140}\s+\+\s+\d{1,12}$',
  );
  return text.split('\n').where(frame.hasMatch).take(24);
}
