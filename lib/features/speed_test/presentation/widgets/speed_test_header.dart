import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_headline.dart';
import 'package:flutter/material.dart';

/// The Speed Test page title: "DefyxVPN is ready to speed test", or
/// "is testing speed" while a test runs.
class SpeedTestHeader extends StatelessWidget {
  final SpeedTestStep step;

  const SpeedTestHeader({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ready = step == SpeedTestStep.ready;
    return DefyxHeadline(
      page: l10n.speedTest,
      first: ready ? l10n.statusIsReady : l10n.statusIs,
      second: ready ? l10n.statusToSpeedTest : l10n.statusTestingSpeed,
      secondWeight: FontWeight.w700,
    );
  }
}
