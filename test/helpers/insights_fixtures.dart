import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/live_data.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';

/// Two made-up weeks, oldest day first as a device would record them: a
/// session most mornings over six methods and six exit countries, one
/// quiet day, and two sessions today.
InsightsHistory sampleHistory(DateTime now) {
  const methods = ['XRAY', 'GOOL', 'PSIPHON', 'OUTLINE', 'WARP', 'DNSTT'];
  const exits = ['us', 'ir', 'gb', 'fr', 'cn', 'de'];
  var history = const InsightsHistory();
  for (var i = InsightsHistory.keepDays - 1; i >= 0; i--) {
    if (i == 8) continue;
    final start = DateTime(now.year, now.month, now.day - i, 7);
    history = history.addProtected(
      start,
      start.add(Duration(minutes: 20 + (i * 53) % 400)),
      method: methods[i % methods.length],
      exit: exits[(i * 5) % exits.length],
    );
  }
  final today = DateTime(now.year, now.month, now.day, 9);
  return history.addProtected(
    today,
    today.add(const Duration(hours: 2, minutes: 15)),
    method: 'XRAY',
    exit: 'us',
  );
}

/// [history] with what went through on each of its days but one: 12 GB of
/// the apps and at least 35 MB of Defyx itself on [now]'s, less before.
InsightsHistory withData(InsightsHistory history, DateTime now) =>
    history.addData(
      [
        for (var i = InsightsHistory.keepDays - 1; i > 0; i--)
          if (i != 8)
            DataUse(
              since: -i,
              appsDown: 400000000 + (i * 2700000000) % 9100000000,
              appsUp: 200000000 + (i * 1700000000) % 4300000000,
              until: DateTime(now.year, now.month, now.day - i, 12),
            ),
        const DataUse(
          since: 1,
          appsDown: 8200000000,
          appsUp: 4100000000,
          ownDown: 34600000,
        ),
      ],
      counted: const [],
      now: now,
    );

/// A minute of 1.2 MB sent and 5.7 MB received.
const sampleLive = LiveData([
  (up: 20000, down: 100000),
  (up: 40000, down: 300000),
  (up: 130000, down: 900000),
  (up: 220000, down: 800000),
  (up: 240000, down: 600000),
  (up: 180000, down: 700000),
  (up: 120000, down: 900000),
  (up: 90000, down: 600000),
  (up: 70000, down: 300000),
  (up: 40000, down: 200000),
  (up: 30000, down: 200000),
  (up: 20000, down: 100000),
]);
