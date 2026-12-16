import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/vpn/domain/network_memory.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps NetworkMemory on the device and feeds it what the core reports:
/// the network of the attempt (`asn` in its Firebase messages) and how each
/// method did. It learns always; the order changes only when the flowline
/// settings turn `networkMemory` on (VpnConnectionFlow).
class NetworkMemoryStore {
  NetworkMemoryStore({
    Future<SharedPreferences> Function()? prefs,
    DateTime Function()? clock,
  }) : _prefs = prefs ?? SharedPreferences.getInstance,
       _clock = clock ?? DateTime.now;

  static final instance = NetworkMemoryStore();

  static const _storageKey = 'network_memory_v1';

  /// The network seen last is assumed for the next connect within this time.
  static const networkFresh = Duration(hours: 12);

  final Future<SharedPreferences> Function() _prefs;
  final DateTime Function() _clock;
  NetworkMemory? _memory;
  String? _network;
  DateTime? _seenAt;
  bool _seenThisAttempt = false;

  Future<NetworkMemory> _load() async {
    if (_memory != null) return _memory!;
    try {
      final raw = (await _prefs()).getString(_storageKey);
      _memory = NetworkMemory.fromJson(raw == null ? null : jsonDecode(raw));
    } catch (e) {
      AppLog.error('Network memory unreadable, starting empty: $e');
      _memory = NetworkMemory();
    }
    return _memory!;
  }

  /// A connect attempt starts: outcomes count only once its network is known.
  void attemptStarted() => _seenThisAttempt = false;

  void noteNetwork(String network) {
    if (network.trim().isEmpty) return;
    _network = network;
    _seenAt = _clock();
    _seenThisAttempt = true;
  }

  Future<void> record(String? method, {required bool ok}) async {
    final network = _network;
    if (!_seenThisAttempt || network == null || method == null) return;
    final memory = await _load();
    memory.record(network, method, ok: ok, now: _clock());
    try {
      await (await _prefs()).setString(
        _storageKey,
        jsonEncode(memory.toJson()),
      );
    } catch (e) {
      AppLog.error('Network memory not saved: $e');
    }
  }

  /// [pattern] (comma-separated methods, the core's try order) with the
  /// method that works on the current network first.
  Future<String> order(String pattern) async {
    final network = _network, seenAt = _seenAt;
    if (network == null ||
        seenAt == null ||
        _clock().difference(seenAt) > networkFresh) {
      return pattern;
    }
    final methods = pattern.split(',');
    return (await _load()).order(network, methods).join(',');
  }
}
