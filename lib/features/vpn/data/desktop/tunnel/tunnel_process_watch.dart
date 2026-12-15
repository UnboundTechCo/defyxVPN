import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// The error for a tunnel process that exited with [code] before it
/// reported back, with whatever it printed.
String tunnelExitError(int code, String output) {
  final String details = output.trim();
  return details.isEmpty
      ? 'the tunnel process exited with code $code'
      : 'the tunnel process exited with code $code: $details';
}

/// Whether [message] is the tunnel process's greeting carrying [token].
bool isTunnelHello(Map<String, dynamic> message, String? token) =>
    message['type'] == 'hello' && message['token'] == token;

/// The text of a `log` event worth showing, or null.
String? tunnelLogText(Map<String, dynamic> message) {
  if (message['name'] != 'log') return null;
  final String text = '${message['message']}'.trim();
  return text.isEmpty ? null : text;
}

/// Hands each non-blank chunk [process] prints to [onOutput], and when it
/// exits before [handshake] completes, reports why to [onExitedEarly] and
/// completes [handshake] with false.
void watchTunnelProcess(
  Process? process,
  Completer<bool> handshake, {
  required void Function(String text) onOutput,
  required void Function(String error) onExitedEarly,
}) {
  final StringBuffer output = StringBuffer();
  void collect(String chunk) {
    output.write(chunk);
    final String text = chunk.trim();
    if (text.isEmpty) return;
    onOutput(text);
  }

  process?.stdout.transform(utf8.decoder).listen(collect);
  process?.stderr.transform(utf8.decoder).listen(collect);
  process?.exitCode.then((int code) {
    if (!handshake.isCompleted) {
      onExitedEarly(tunnelExitError(code, output.toString()));
      handshake.complete(false);
    }
  });
}
