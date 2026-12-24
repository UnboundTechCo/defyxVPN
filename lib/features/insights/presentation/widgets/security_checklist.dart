import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_row.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Each [SecurityCheck] with what it came to, drawn as a [CheckRow].
/// A tap on a check explains it.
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
            text: _text(l10n, checks[i], inputs.resultOf(checks[i])),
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
  ) {
    final result = inputs.resultOf(check);
    InsightsExplainer.show(
      context,
      title: _title(l10n, check, result),
      body: result == CheckResult.sameCountry
          ? l10n.insightsCheckInfoSameCountry
          : _info(l10n, check),
    );
  }

  /// The sheet's one title: where [check] stands now. In the device's own
  /// country it is the row's text, and the explanation says so.
  String _title(AppLocalizations l10n, SecurityCheck check, CheckResult r) {
    if (r == CheckResult.sameCountry) return _text(l10n, check, r);
    if (r == CheckResult.unknown) {
      final measuring = inputs.isMeasuring(check);
      final state = CheckRow.stateText(l10n, r, measuring: measuring);
      return '${_text(l10n, check, r)}: $state';
    }
    final ok = r == CheckResult.passed;
    return switch (check) {
      SecurityCheck.connectedToVpn =>
        ok
            ? l10n.insightsTitleConnectedPassed
            : l10n.insightsTitleConnectedFailed,
      SecurityCheck.dnsActive =>
        ok
            ? l10n.insightsTitleDnsActivePassed
            : l10n.insightsTitleDnsActiveFailed,
      SecurityCheck.noDnsLeaks =>
        ok
            ? l10n.insightsTitleNoDnsLeaksPassed
            : l10n.insightsTitleNoDnsLeaksFailed,
      SecurityCheck.locationHidden =>
        ok
            ? l10n.insightsTitleLocationPassed
            : l10n.insightsTitleLocationFailed,
      SecurityCheck.ipHidden =>
        ok
            ? l10n.insightsTitleIpHiddenPassed
            : l10n.insightsTitleIpHiddenFailed,
    };
  }

  String _info(AppLocalizations l10n, SecurityCheck check) => switch (check) {
    SecurityCheck.connectedToVpn => l10n.insightsCheckInfoConnected,
    SecurityCheck.dnsActive => l10n.insightsCheckInfoDnsActive,
    SecurityCheck.noDnsLeaks => l10n.insightsCheckInfoNoDnsLeaks,
    SecurityCheck.locationHidden => l10n.insightsCheckInfoLocation,
    SecurityCheck.ipHidden => l10n.insightsCheckInfoIpHidden,
  };

  /// The row's text: the check's name, or that the exit is in the device's
  /// own country, as "Location is hidden" would read as a fault there.
  String _text(AppLocalizations l10n, SecurityCheck check, CheckResult r) {
    if (r == CheckResult.sameCountry) return l10n.insightsCheckSameCountry;
    return switch (check) {
      SecurityCheck.connectedToVpn => l10n.insightsCheckConnected,
      SecurityCheck.dnsActive => l10n.insightsCheckDnsActive,
      SecurityCheck.noDnsLeaks => l10n.insightsCheckNoDnsLeaks,
      SecurityCheck.locationHidden => l10n.insightsCheckLocation,
      SecurityCheck.ipHidden => l10n.insightsCheckIpHidden,
    };
  }
}
