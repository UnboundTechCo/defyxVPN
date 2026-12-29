import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// The app's order of a plan's countries: the fastest first, as the flowline
/// has them (`SettingsGroup.fastest`). One that lately failed to connect
/// goes after the others, so that not every connect waits for it. The plan's
/// SOS backup keeps its place.
abstract class FastestFirst {
  /// How long a country that failed stays behind the others.
  static const _behindFor = Duration(days: 3);

  /// [rows], the methods of a plan of [group], in that order. Null when there
  /// is only one country, or the flowline's order isn't known.
  static List<SettingsItem>? sorted(
    SettingsGroup group,
    List<SettingsItem> rows,
    DateTime now,
  ) {
    final countries = rows.where((row) => !row.isSos).toList();
    final areKnown = countries.every(
      (row) => group.fastest.contains(row.title),
    );
    if (countries.length < 2 || !areKnown) return null;

    int place(SettingsItem row) =>
        group.fastest.indexOf(row.title) +
        (_isBehind(group, row.title, now) ? group.fastest.length : 0);
    countries.sort((a, b) => place(a).compareTo(place(b)));
    final next = countries.iterator;
    return [
      for (final row in rows)
        if (row.isSos) row else (next..moveNext()).current,
    ];
  }

  /// [group] with the country [title] noted as one that just failed; null
  /// when it isn't a plan's country, or failed lately already.
  static SettingsGroup? withFailure(
    SettingsGroup group,
    String title, [
    DateTime? now,
  ]) {
    final at = now ?? DateTime.now();
    if (!group.fastest.contains(title) || _failedLately(group, title, at)) {
      return null;
    }
    return group.copyWith(failedAt: {...group.failedAt, title: at});
  }

  /// A country known to connect well on this network failed by chance.
  static bool _isBehind(SettingsGroup group, String title, DateTime now) =>
      _failedLately(group, title, now) && !group.bestMethods.contains(title);

  static bool _failedLately(SettingsGroup group, String title, DateTime now) {
    final failedAt = group.failedAt[title];
    return failedAt != null && now.difference(failedAt) < _behindFor;
  }
}
