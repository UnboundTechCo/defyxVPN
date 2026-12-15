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

/// What the tunnel process prints, as it comes: [goCrash] collects a Go
/// panic or fatal error from its stderr, and [done] completes once both of
/// its output streams have ended.
class TunnelProcessOutput {
  TunnelProcessOutput(this.done, this.goCrash);

  final Future<void> done;
  final StringBuffer goCrash;
}

/// The most of a Go crash kept from stderr.
const int _maxGoCrashChars = 48 * 1024;

/// Hands each non-blank line [process] prints to [onOutput], and when it
/// exits before [handshake] completes, reports its exit code to
/// [onExitedEarly] and completes [handshake] with false. Null without a
/// process.
TunnelProcessOutput? watchTunnelProcess(
  Process? process,
  Completer<bool> handshake, {
  required void Function(String text) onOutput,
  required void Function(int code) onExitedEarly,
}) {
  if (process == null) return null;
  final goCrash = StringBuffer();
  final header = RegExp(r'^(panic|fatal error): ');
  void collect(String line, {required bool stderr}) {
    if (stderr && (goCrash.isNotEmpty || header.hasMatch(line))) {
      final space = _maxGoCrashChars - goCrash.length - 1;
      if (space > 0) {
        goCrash.writeln(line.length > space ? line.substring(0, space) : line);
      }
    }
    if (line.trim().isEmpty) return;
    onOutput(line);
  }

  const decoder = Utf8Decoder(allowMalformed: true);
  Future<void> lines(Stream<List<int>> stream, {required bool stderr}) => stream
      .transform(decoder)
      .transform(const LineSplitter())
      .forEach((line) => collect(line, stderr: stderr));

  final done = Future.wait<void>([
    lines(process.stdout, stderr: false),
    lines(process.stderr, stderr: true),
  ]).then<void>((_) {}, onError: (Object _) {});
  process.exitCode.then((int code) {
    if (!handshake.isCompleted) {
      onExitedEarly(code);
      handshake.complete(false);
    }
  });
  return TunnelProcessOutput(done, goCrash);
}
