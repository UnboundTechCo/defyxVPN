import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

/// The title of a connection-method section.
String methodSectionTitle(MethodSection section, AppLocalizations l10n) =>
    switch (section) {
      MethodSection.premium => l10n.settingsMethodsPremium,
      MethodSection.market => l10n.settingsMethodsMarket,
      MethodSection.builtIn => l10n.settingsMethodsBuiltIn,
      MethodSection.rewards => l10n.settingsMethodsRewards,
    };

/// A method's caption: seller or features, then days left.
String? methodCaption(SettingsItem item, DateTime now, AppLocalizations l10n) {
  final parts = <String>[];
  if (item.seller != null) {
    parts.add(l10n.settingsMethodsBySeller(isolateText(item.seller!)));
  } else {
    parts.addAll(item.features);
  }
  final ends = item.expiresAt;
  if (ends != null) {
    if (!ends.isAfter(now)) {
      parts.add(l10n.settingsMethodsExpired);
    } else {
      final days = (ends.difference(now).inMinutes / 1440).round();
      parts.add(l10n.settingsMethodsDaysLeft(days < 1 ? 1 : days));
    }
  }
  // Each part keeps its own direction, so Latin names and Persian text
  // don't get reordered into each other.
  return parts.isEmpty ? null : parts.map(isolateText).join(' · ');
}

/// [text] wrapped in a Unicode first-strong isolate.
String isolateText(String text) => '\u2068$text\u2069';
