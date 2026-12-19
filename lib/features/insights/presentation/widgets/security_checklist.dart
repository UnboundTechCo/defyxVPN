import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_row.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Each [SecurityCheck] with what it came to: ticked when it passed, an
/// empty circle when it failed, dimmed while nothing measured it, pulsing
/// while its answer is on the way. A tap on a check explains it.
class SecurityChecklist extends StatelessWidget {
  const SecurityChecklist({super.key, required this.inputs});

  final SecurityInputs inputs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final still = InsightsStyle.still(context);
    const checks = SecurityCheck.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < checks.length; i++)
          CheckRow(
            text: _text(l10n, checks[i]),
            result: inputs.resultOf(checks[i]),
            measuring: inputs.isMeasuring(checks[i]),
            delay: i / checks.length * 0.6,
            still: still,
            onTap: () => _explain(context, l10n, checks[i]),
          ),
      ],
    );
  }

  void _explain(
    BuildContext context,
    AppLocalizations l10n,
    SecurityCheck check,
  ) => InsightsExplainer.show(
    context,
    title: _text(l10n, check),
    body: _info(l10n, check),
    now: l10n.insightsCheckNow(
      CheckRow.stateText(l10n, inputs.resultOf(check)),
    ),
  );

  String _info(AppLocalizations l10n, SecurityCheck check) => switch (check) {
    SecurityCheck.connectedToVpn => l10n.insightsCheckInfoConnected,
    SecurityCheck.dnsActive => l10n.insightsCheckInfoDnsActive,
    SecurityCheck.noDnsLeaks => l10n.insightsCheckInfoNoDnsLeaks,
    SecurityCheck.locationHidden => l10n.insightsCheckInfoLocation,
    SecurityCheck.ipHidden => l10n.insightsCheckInfoIpHidden,
  };

  String _text(AppLocalizations l10n, SecurityCheck check) => switch (check) {
    SecurityCheck.connectedToVpn => l10n.insightsCheckConnected,
    SecurityCheck.dnsActive => l10n.insightsCheckDnsActive,
    SecurityCheck.noDnsLeaks => l10n.insightsCheckNoDnsLeaks,
    SecurityCheck.locationHidden => l10n.insightsCheckLocation,
    SecurityCheck.ipHidden => l10n.insightsCheckIpHidden,
  };
}
