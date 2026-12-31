import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_headline.dart';
import 'package:flutter/material.dart';

/// "DefyxVPN is / yours to trust", the same headline as the other pages.
/// The shield and the checks under it say whether the connection is secure.
class InsightsHeader extends StatelessWidget {
  const InsightsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefyxHeadline(
      page: l10n.insightsTitle,
      first: l10n.insightsHeadlineIs,
      second: l10n.insightsHeadlineTrust,
    );
  }
}
