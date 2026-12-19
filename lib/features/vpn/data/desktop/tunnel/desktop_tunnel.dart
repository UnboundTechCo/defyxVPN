import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/elevated_launcher.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_channel.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_link.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_output_log.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_process_watch.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_session_file.dart';

class DesktopTunnel {
  DesktopTunnel._();

  static final DesktopTunnel instance = DesktopTunnel._();

  static const Duration _handshakeTimeout = Duration(seconds: 120);

  late final TunnelChannel _channel = TunnelChannel(
    onMessage: _onMessage,
    onDropped: _onDropped,
  );
  Process? _process;
  TunnelProcessOutput? _output;
  File? _sessionFile;
  Future<bool>? _preparing;
  bool _tunnelUp = false;
  String? _lastError;

  // Set while the app itself ends the tunnel process.
  bool _exiting = false;

  final TunnelOutputLog _recentOutput = TunnelOutputLog();

  void Function(String message)? onLog;

  bool get isSupported => Platform.isLinux || Platform.isWindows;

  bool get isConnected => _channel.isConnected;

  bool get isTunnelUp => _tunnelUp;

  String? get lastError => _lastError;

  Future<bool> prepare() {
    if (_channel.isConnected) return Future<bool>.value(true);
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
    if (!_channel.isConnected) {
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
      if (_channel.isConnected) {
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
      _sessionFile = await writeTunnelSession(await _channel.open());

      final Completer<bool> handshake = Completer<bool>();
      _channel.accept(handshake);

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
      _output = watchTunnelProcess(
        _process,
        handshake,
        onOutput: _log,
        onExitedEarly: (int code) =>
            _lastError = tunnelExitError(code, _recentOutput.text),
      );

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

  void _onMessage(Map<String, dynamic> message) {
    if (message['type'] != 'event') return;
    if (message['name'] == 'tunnelStopped') _tunnelUp = false;
    final String? text = tunnelLogText(message);
    if (text != null) _log(text);
  }

  void _log(String text) {
    _recentOutput.remember(text);
    onLog?.call(text);
  }

  void _onDropped() {
    _tunnelUp = false;
    if (!_exiting) unawaited(_recentOutput.reportUnexpectedEnd(_output));
  }

  Future<Map<String, dynamic>> _request(
    String name, [
    Map<String, dynamic> arguments = const <String, dynamic>{},
  ]) => _channel.request(name, arguments);

  Future<void> _deleteSessionFile() async {
    await deleteTunnelSession(_sessionFile);
    _sessionFile = null;
  }

  Future<void> _teardown() async {
    _tunnelUp = false;
    _process = null;
    _output = null;
    await _channel.close();
    await _deleteSessionFile();
  }
}
