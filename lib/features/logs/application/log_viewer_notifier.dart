import 'dart:async';

import 'package:defyx_vpn/core/logging/log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// State class for logs
class LogsState {
  final List<String> logs;
  final bool isLoading;

  LogsState({this.logs = const [], this.isLoading = false});

  LogsState copyWith({List<String>? logs, bool? isLoading}) {
    return LogsState(
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// Provider for logs state
class LogsNotifier extends StateNotifier<LogsState> {
  LogsNotifier() : super(LogsState());
  Timer? _refreshTimer;
  final log = Log();

  /// Lines shown at most.
  static const shownLines = 200;

  // Where in the log the shown lines end (Log.position).
  int _seen = 0;

  /// Shows the newest lines, from the start: when the log screen opens.
  void showLatest() {
    final latest = log.linesSince(0);
    _seen = latest.position;
    final lines = latest.lines;
    state = state.copyWith(
      logs: lines.length > shownLines
          ? lines.sublist(lines.length - shownLines)
          : lines,
    );
  }

  /// Adds the lines logged since the last look. Only the new ones are read:
  /// the whole log was split and compared every second before.
  Future<void> fetchLogs() async {
    try {
      final update = log.linesSince(_seen);
      _seen = update.position;
      if (update.lines.isEmpty) return;
      var updated = [...state.logs, ...update.lines];
      if (updated.length > shownLines) {
        updated = updated.sublist(updated.length - shownLines);
      }
      state = state.copyWith(logs: updated);
    } catch (e) {
      debugPrint('Error fetching logs: $e');
    }
  }

  void clearLogs() {
    state = state.copyWith(logs: []);

    // Clear logs in WarpPlus too and ensure clearUILogs is true since this is explicitly called to clear UI
    Log().clearLogs();
  }

  // Check if the auto-refresh timer is active
  bool isRefreshing() {
    return _refreshTimer != null && _refreshTimer!.isActive;
  }

  void startAutoRefresh() {
    stopAutoRefresh();

    // Use a more frequent timer (500ms) to ensure we catch all logs
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => fetchLogs(),
    );
  }

  void stopAutoRefresh() {
    if (_refreshTimer != null) {
      _refreshTimer!.cancel();
      _refreshTimer = null;
    }
  }

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}

// Provider for the logs state
final logsProvider = StateNotifierProvider<LogsNotifier, LogsState>((ref) {
  return LogsNotifier();
});
