import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

/// A change to make to the stored history.
typedef HistoryChange = InsightsHistory Function(InsightsHistory);

/// Turns connection state changes into [InsightsHistory] updates: protected
/// time from connected until the VPN leaves it, in segments that each keep
/// one connection method and one exit country.
class ConnectionTracker {
  DateTime? _since;
  String _method = '';
  String _exit = '';

  /// Where an earlier run of the app saved this connection up to; set
  /// before the first state, so a restart doesn't count that time again.
  DateTime? resumeAfter;

  /// Where the history holds this connection up to; null while it isn't
  /// connected.
  DateTime? get countedUntil => _since;

  /// Saves the time so far while connected, so a killed app loses little.
  HistoryChange? checkpoint(DateTime now) {
    final since = _since;
    if (since == null || !now.isAfter(since)) return null;
    _since = now;
    return _segment(since, now);
  }

  /// The connection method's group, as the core reports it. A new method
  /// while connected ends the segment so far.
  HistoryChange? noteMethod(String method, DateTime now) {
    final name = method.toUpperCase();
    if (name.isEmpty || name == _method) return null;
    return _change(now, () => _method = name, adopt: _method.isEmpty);
  }

  /// The country traffic leaves from, while connected. The first one known
  /// counts for the whole segment, as it arrives a moment after connecting.
  HistoryChange? noteExit(String country, DateTime now) {
    final code = country.toLowerCase();
    if (_since == null || code.isEmpty || code == 'xx' || code == _exit) {
      return null;
    }
    return _change(now, () => _exit = code, adopt: _exit.isEmpty);
  }

  /// The change [state] makes to the history, or null for none.
  HistoryChange? onState(ConnectionState state, DateTime now) {
    final since = _since;
    if (state.status == ConnectionStatus.connected) {
      final start = state.connectedAt ?? now;
      final resume = resumeAfter;
      _since ??= resume != null && resume.isAfter(start) ? resume : start;
      return null;
    }
    if (since == null) return null;
    _since = null;
    resumeAfter = null;
    final ended = _segment(since, now);
    _exit = '';
    return ended;
  }

  HistoryChange? _change(
    DateTime now,
    void Function() apply, {
    required bool adopt,
  }) {
    final since = _since;
    if (since == null || adopt) {
      apply();
      return null;
    }
    final ended = _segment(since, now);
    apply();
    _since = now;
    return ended;
  }

  HistoryChange _segment(DateTime from, DateTime to) {
    final method = _method;
    final exit = _exit;
    return (h) => h.addProtected(from, to, method: method, exit: exit);
  }
}
