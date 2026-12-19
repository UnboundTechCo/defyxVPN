import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// [items] with rewards sorted by end date, soonest first (no date last).
/// Everything else keeps its place.
List<SettingsItem> rewardsBySoonestEnd(List<SettingsItem> items) {
  final rewards = [
    for (var i = 0; i < items.length; i++)
      if (items[i].section == MethodSection.rewards) (i, items[i]),
  ];
  final sorted = [...rewards]
    ..sort((a, b) {
      final aEnds = a.$2.expiresAt;
      final bEnds = b.$2.expiresAt;
      if (aEnds == null || bEnds == null) {
        if (aEnds == bEnds) return a.$1.compareTo(b.$1);
        return aEnds == null ? 1 : -1;
      }
      final byDate = aEnds.compareTo(bEnds);
      return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
    });
  final result = [...items];
  for (var i = 0; i < rewards.length; i++) {
    result[rewards[i].$1] = sorted[i].$2;
  }
  return result;
}
