import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_mark.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Each [SecurityCheck] with what it came to: ticked when it passed, an
/// empty circle when it failed, dimmed while nothing measured it.
class SecurityChecklist extends StatelessWidget {
  const SecurityChecklist({super.key, required this.inputs});

  final SecurityInputs inputs;

  /// The distance from one check to the next.
  static const double pitch = 26;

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
          _CheckRow(
            text: _text(l10n, checks[i]),
            result: inputs.resultOf(checks[i]),
            delay: i / checks.length * 0.6,
            still: still,
          ),
      ],
    );
  }

  String _text(AppLocalizations l10n, SecurityCheck check) => switch (check) {
    SecurityCheck.connectedToVpn => l10n.insightsCheckConnected,
    SecurityCheck.dnsActive => l10n.insightsCheckDnsActive,
    SecurityCheck.noDnsLeaks => l10n.insightsCheckNoDnsLeaks,
    SecurityCheck.locationHidden => l10n.insightsCheckLocation,
    SecurityCheck.ipHidden => l10n.insightsCheckIpHidden,
  };
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.text,
    required this.result,
    required this.delay,
    required this.still,
  });

  final String text;
  final CheckResult result;
  final double delay;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final known = result != CheckResult.unknown;
    final color = known ? Colors.white : Colors.white.withValues(alpha: 0.4);
    final state = switch (result) {
      CheckResult.passed => l10n.insightsCheckPassed,
      CheckResult.failed => l10n.insightsCheckFailed,
      CheckResult.unknown => l10n.insightsCheckUnknown,
    };
    return Semantics(
      label: '$text: $state',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: SecurityChecklist.pitch.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckMark(
              ticked: result == CheckResult.passed,
              color: color,
              delay: delay,
              still: still,
            ),
            SizedBox(width: 10.w),
            Flexible(
              child: AnimatedDefaultTextStyle(
                duration: still ? Duration.zero : InsightsStyle.motion,
                style: InsightsStyle.item(color: color),
                child: Text(
                  text.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
