import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/modules/core/desktop_tunnel/elevated_launcher.dart';
import 'package:defyx_vpn/modules/core/desktop_tunnel/tunnel_link.dart';
import 'package:defyx_vpn/shared/services/crash_reporting_service.dart';
import 'package:defyx_vpn/shared/services/desktop_crash_reporter.dart';
import 'package:defyx_vpn/shared/services/desktop_error_logger.dart';
import 'package:defyx_vpn/shared/services/go_crash.dart';
import 'package:path_provider/path_provider.dart';

class DesktopTunnel {
  DesktopTunnel._();

  static final DesktopTunnel instance = DesktopTunnel._();

  static const Duration _handshakeTimeout = Duration(seconds: 120);
  static const Duration _commandTimeout = Duration(seconds: 45);

  ServerSocket? _server;
  TunnelLink? _link;
  Process? _process;
  Future<void>? _processOutputDone;
  StringBuffer? _goCrashOutput;
  File? _sessionFile;
  String? _token;
  Completer<bool>? _handshake;
  Future<bool>? _preparing;
  final Map<int, Completer<Map<String, dynamic>>> _requests =
      <int, Completer<Map<String, dynamic>>>{};
  int _nextRequestId = 1;
  bool _tunnelUp = false;
  String? _lastError;

  // Set while the app itself ends the tunnel process.
  bool _exiting = false;

  // The tunnel process's last output lines (its stderr carries a Go panic),
  // for the report when it ends without being asked to.
  static const int _recentOutputLines = 60;
  final List<String> _recentOutput = <String>[];

  void Function(String message)? onLog;

  bool get isSupported => Platform.isLinux || Platform.isWindows;

  bool get isConnected => _link != null;

  bool get isTunnelUp => _tunnelUp;

  String? get lastError => _lastError;

  Future<bool> prepare() {
    if (_link != null) return Future<bool>.value(true);
    return _preparing ??= _spawn().whenComplete(() => _preparing = null);
  }

  Future<bool> start({
    required String mode,
    required String rules,
    required String apps,
    String dns = '',
  }) async {
    if (!await prepare()) return false;
    try {
      final Map<String, dynamic> reply = await _request(
        'start',
        <String, dynamic>{
          'mode': mode,
          'rules': rules,
          'apps': apps,
          'dns': dns,
        },
      );
      _tunnelUp = reply['ok'] == true;
      if (!_tunnelUp) {
        _lastError = reply['error'] as String? ?? 'the tunnel refused to start';
      }
      return _tunnelUp;
    } catch (error) {
      _lastError = '$error';
      _tunnelUp = false;
      return false;
    }
  }

  Future<void> stop() async {
    if (_link == null) {
      _tunnelUp = false;
      return;
    }
    try {
      await _request('stop');
    } catch (error) {
      _lastError = '$error';
    }
    _tunnelUp = false;
  }

  Future<void> dispose() async {
    _exiting = true;
    try {
      if (_link != null) {
        try {
          await _request('exit').timeout(const Duration(seconds: 5));
        } catch (_) {}
      }
      await _teardown();
    } finally {
      _exiting = false;
    }
  }

  Future<bool> _spawn() async {
    if (!isSupported) {
      _lastError = 'elevation is not available on this platform';
      return false;
    }

    await _teardown();

    try {
      final ServerSocket server = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      _server = server;
      _token = TunnelSession.createToken();
      _sessionFile = await _writeSession(
        TunnelSession(port: server.port, token: _token!),
      );

      final Completer<bool> handshake = Completer<bool>();
      _handshake = handshake;
      server.listen(_onConnection, onError: (_) {});

      final ElevationResult result = await ElevatedLauncher.launch(<String>[
        tunnelFlag,
        sessionFlag,
        _sessionFile!.path,
      ]);
      if (!result.launched) {
        _lastError = result.error ?? 'elevation was declined';
        await _teardown();
        return false;
      }

      _process = result.process;
      final process = result.process;
      if (process != null) {
        final goCrash = _goCrashOutput = StringBuffer();
        final header = RegExp(r'^(panic|fatal error): ');
        void collect(String line, {required bool stderr}) {
          if (stderr && (goCrash.isNotEmpty || header.hasMatch(line))) {
            const maxChars = 48 * 1024;
            final space = maxChars - goCrash.length - 1;
            if (space > 0) {
              goCrash.writeln(
                line.length > space ? line.substring(0, space) : line,
              );
            }
          }
          if (line.trim().isEmpty) return;
          _remember(line);
          onLog?.call(line);
        }

        const decoder = Utf8Decoder(allowMalformed: true);
        _processOutputDone = Future.wait<void>([
          process.stdout
              .transform(decoder)
              .transform(const LineSplitter())
              .forEach((line) => collect(line, stderr: false)),
          process.stderr
              .transform(decoder)
              .transform(const LineSplitter())
              .forEach((line) => collect(line, stderr: true)),
        ]).then<void>((_) {}, onError: (Object _) {});
      }

      _process?.exitCode.then((int code) {
        if (!handshake.isCompleted) {
          final String details = _recentOutput.join('\n').trim();
          _lastError = details.isEmpty
              ? 'the tunnel process exited with code $code'
              : 'the tunnel process exited with code $code: $details';
          handshake.complete(false);
        }
      });

      final bool connected = await handshake.future.timeout(
        _handshakeTimeout,
        onTimeout: () {
          _lastError = 'the tunnel process did not report back in time';
          return false;
        },
      );

      if (!connected) {
        await _teardown();
        return false;
      }

      await _deleteSessionFile();
      return true;
    } catch (error) {
      _lastError = '$error';
      await _teardown();
      return false;
    }
  }

  void _onConnection(Socket socket) {
    if (!socket.remoteAddress.isLoopback || _link != null) {
      socket.destroy();
      return;
    }

    final TunnelLink link = TunnelLink(socket);
    bool authenticated = false;

    link.messages.listen(
      (Map<String, dynamic> message) {
        if (!authenticated) {
          if (message['type'] == 'hello' && message['token'] == _token) {
            authenticated = true;
            _link = link;
            final Completer<bool>? handshake = _handshake;
            if (handshake != null && !handshake.isCompleted) {
              handshake.complete(true);
            }
          } else {
            link.dispose();
          }
          return;
        }
        _onMessage(message);
      },
      onDone: () => _onDisconnected(link),
      onError: (_) => _onDisconnected(link),
    );
  }

  void _onMessage(Map<String, dynamic> message) {
    switch (message['type']) {
      case 'reply':
        final dynamic id = message['id'];
        final Completer<Map<String, dynamic>>? completer = _requests.remove(id);
        if (completer != null && !completer.isCompleted) {
          completer.complete(message);
        }
        break;
      case 'event':
        if (message['name'] == 'tunnelStopped') _tunnelUp = false;
        if (message['name'] == 'log') {
          final String text = '${message['message']}'.trim();
          if (text.isNotEmpty) {
            _remember(text);
            onLog?.call(text);
          }
        }
        break;
    }
  }

  void _onDisconnected(TunnelLink link) {
    if (_link != link) return;
    _link = null;
    _tunnelUp = false;
    for (final Completer<Map<String, dynamic>> completer in _requests.values) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('the tunnel process disconnected'));
      }
    }
    _requests.clear();
    if (!_exiting) {
      unawaited(
        _reportUnexpectedEnd(
          _recentOutput.join('\n'),
          _goCrashOutput,
          _processOutputDone,
        ),
      );
    }
  }

  void _remember(String text) {
    _recentOutput.addAll(text.split('\n'));
    final int extra = _recentOutput.length - _recentOutputLines;
    if (extra > 0) _recentOutput.removeRange(0, extra);
  }

  // The tunnel process runs the core outside the app, so its crashes reach
  // neither the app's error handlers nor the core's crash log: what is left
  // is the link dropping, and the process's last words.
  Future<void> _reportUnexpectedEnd(
    String recentOutput,
    StringBuffer? goCrash,
    Future<void>? outputDone,
  ) async {
    // The link can close before the kernel delivers the rest of stderr.
    await outputDone?.timeout(
      const Duration(milliseconds: 350),
      onTimeout: () {},
    );
    final output = goCrash != null && goCrash.isNotEmpty
        ? goCrash.toString()
        : recentOutput;
    const String reason = 'The tunnel process ended unexpectedly';
    DesktopErrorLogger().logError(
      reason,
      output.isEmpty ? 'no output' : output,
    );

    final int panic = output.indexOf(
      RegExp(r'^(panic|fatal error): ', multiLine: true),
    );
    final GoTrace? trace = panic >= 0
        ? GoTrace.parse(output.substring(panic))
        : null;
    CrashReportingService().recordError(
      trace != null ? GoCrash(trace.summary) : StateError(reason),
      trace?.stackTrace,
      reason: reason,
      fatal: true,
      source: CrashSource.tunnel,
      type: trace == null ? CrashType.tunnelExit : CrashType.goFatal,
    );
  }

  Future<Map<String, dynamic>> _request(
    String name, [
    Map<String, dynamic> arguments = const <String, dynamic>{},
  ]) {
    final TunnelLink? link = _link;
    if (link == null) {
      return Future<Map<String, dynamic>>.error(
        StateError('the tunnel process is not connected'),
      );
    }

    final int id = _nextRequestId++;
    final Completer<Map<String, dynamic>> completer =
        Completer<Map<String, dynamic>>();
    _requests[id] = completer;
    link.send(<String, dynamic>{
      'type': 'command',
      'id': id,
      'name': name,
      ...arguments,
    });

    return completer.future.timeout(
      _commandTimeout,
      onTimeout: () {
        _requests.remove(id);
        throw TimeoutException('the tunnel did not answer "$name" in time');
      },
    );
  }

  Future<File> _writeSession(TunnelSession session) async {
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

  Future<void> _deleteSessionFile() async {
    try {
      await _sessionFile?.delete();
    } catch (_) {}
    _sessionFile = null;
  }

  Future<void> _teardown() async {
    final TunnelLink? link = _link;
    _link = null;
    _tunnelUp = false;
    _handshake = null;
    _token = null;
    _process = null;
    _processOutputDone = null;
    _goCrashOutput = null;
    _requests.clear();
    await link?.dispose();
    await _server?.close();
    _server = null;
    await _deleteSessionFile();
  }
}
