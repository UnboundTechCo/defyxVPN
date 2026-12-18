import 'package:defyx_vpn/features/insights/domain/insights_history.dart';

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
