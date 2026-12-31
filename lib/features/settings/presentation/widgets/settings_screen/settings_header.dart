import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_headline.dart';
import 'package:flutter/material.dart';

/// The Settings page title: "DefyxVPN is yours to shape".
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefyxHeadline(
      page: l10n.settings,
      first: l10n.statusIs,
      second: l10n.statusYoursToShape,
    );
  }
}
