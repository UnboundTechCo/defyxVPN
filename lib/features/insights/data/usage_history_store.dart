import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Insights history in SharedPreferences on the device. Each save keeps
/// only the last two weeks; [clear] removes them.
class UsageHistoryStore {
  UsageHistoryStore({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const String key = 'insights_history';

  /// How far the history holds the connection that is still on; kept only
  /// while connected.
  static const String countedKey = 'insights_counted_until';

  /// The core's data sums that are in the history. They outlive [clear]:
  /// without them the next count would bring back what it deleted.
  static const String countedDataKey = 'insights_counted_data';

  final DateTime Function() _now;

  Future<void> _last = Future.value();

  Future<InsightsHistory> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return const InsightsHistory();
    try {
      return InsightsHistory.fromJson(jsonDecode(raw)).pruned(_now());
    } catch (e) {
      AppLog.error('Insights history unreadable: $e');
      return const InsightsHistory();
    }
  }

  Future<void> update(InsightsHistory Function(InsightsHistory) change) =>
      _inTurn((prefs) async => _save(prefs, change(await load())));

  /// Adds what the core's [runs] carried since they were last counted.
  Future<void> countData(List<DataUse> runs) => _inTurn((prefs) async {
    final counted = DataUse.parse(prefs.getString(countedDataKey));
    final next = (await load()).addData(runs, counted: counted, now: _now());
    await prefs.setString(countedDataKey, jsonEncode(runs));
    await _save(prefs, next);
  });

  Future<void> _save(SharedPreferences prefs, InsightsHistory history) =>
      prefs.setString(key, jsonEncode(history.pruned(_now()).toJson()));

  /// One [change] after the other, so none overwrites another.
  Future<void> _inTurn(Future<void> Function(SharedPreferences prefs) change) {
    final done = _last.then(
      (_) async => change(await SharedPreferences.getInstance()),
    );
    _last = done.catchError((_) {});
    return done;
  }

  Future<DateTime?> loadCountedUntil() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(countedKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> saveCountedUntil(DateTime? until) async {
    final prefs = await SharedPreferences.getInstance();
    if (until == null) {
      await prefs.remove(countedKey);
    } else {
      await prefs.setInt(countedKey, until.millisecondsSinceEpoch);
    }
  }

  Future<void> clear() => _inTurn((prefs) => prefs.remove(key));
}
