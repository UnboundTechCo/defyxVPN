import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// Finds plans from method names while the flowline doesn't send plan ids.
///
/// The backend names a plan's methods `<plan> <location>` (or just
/// `<plan>`) and its backup `<plan> SOS`. Locations are free text and can
/// have spaces, so plan names come only from the SOS methods: a paid method
/// belongs to the longest SOS plan name its own name starts with. Methods
/// with no SOS sibling stay single rows.
List<SettingsItem> groupPlansByName(List<SettingsItem> items) {
  bool eligible(SettingsItem item) =>
      item.planId == null &&
      item.itemType == SettingsItemType.toggle &&
      (item.section == MethodSection.premium ||
          item.section == MethodSection.market);

  final names = {
    for (final section in [MethodSection.premium, MethodSection.market])
      section: <String>{
        for (final item in items)
          if (eligible(item) && item.section == section)
            if (_sosPlanName(item.title) case final String name) name,
      },
  };

  final plans = <String, List<int>>{};
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    if (!eligible(item)) continue;
    final name = _planNameOf(item.title.trim(), names[item.section]!);
    if (name == null) continue;
    plans.putIfAbsent('${item.section.name}:$name', () => []).add(i);
  }

  final result = [...items];
  for (final MapEntry(key: key, value: indexes) in plans.entries) {
    if (indexes.length < 2) continue;
    final name = key.substring(key.indexOf(':') + 1);
    for (final i in indexes) {
      final item = items[i];
      final rest = item.title.trim().substring(name.length).trim();
      final isSos = rest.toLowerCase() == 'sos';
      result[i] = item.copyWith(
        planId: 'name:$key',
        planName: item.planName ?? name,
        isSos: item.isSos || isSos,
        country: item.country ?? (isSos || rest.isEmpty ? null : rest),
      );
    }
  }
  return result;
}

final _sosSuffix = RegExp(r'\s+sos$', caseSensitive: false);

String? _sosPlanName(String title) {
  final trimmed = title.trim();
  if (!_sosSuffix.hasMatch(trimmed)) return null;
  final name = trimmed.replaceFirst(_sosSuffix, '').trim();
  return name.isEmpty ? null : name;
}

String? _planNameOf(String title, Set<String> names) {
  String? best;
  for (final name in names) {
    final matches = title == name || title.startsWith('$name ');
    if (matches && (best == null || name.length > best.length)) best = name;
  }
  return best;
}
