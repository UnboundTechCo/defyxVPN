import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_mark.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_spinner.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/locale_text_direction.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One check: its mark and its name, read out with its state. A check
/// that isn't ticked is drawn at half opacity: an arc turns in its circle
/// while it is measured, a dash says that it couldn't be, and an empty
/// circle that it isn't protected. In right-to-left languages
/// the mark is on the right.
class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.text,
    required this.result,
    this.measuring = false,
    required this.delay,
    required this.still,
    this.onTap,
  });

  final String text;
  final CheckResult result;

  /// Unknown only because its answer is on the way.
  final bool measuring;
  final double delay;
  final bool still;

  /// Explains the check.
  final VoidCallback? onTap;

  /// How a check came out, in words.
  static String stateText(
    AppLocalizations l10n,
    CheckResult result, {
    required bool measuring,
  }) => switch (result) {
    CheckResult.passed => l10n.insightsCheckPassed,
    CheckResult.failed => l10n.insightsCheckFailed,
    CheckResult.unknown when measuring => l10n.insightsCheckMeasuring,
    CheckResult.unknown => l10n.insightsCheckUnknown,
    CheckResult.sameCountry => l10n.insightsTitleIpHiddenPassed,
  };

  /// The distance from one check to the next.
  static const double pitch = 26;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ticked = result == CheckResult.passed;
    final color = ticked ? Colors.white : Colors.white.withValues(alpha: 0.5);
    final state = stateText(l10n, result, measuring: measuring);
    final row = Semantics(
      label: '$text: $state',
      button: onTap != null,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: pitch.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                CheckMark(
                  ticked: ticked,
                  color: color,
                  dash: result == CheckResult.unknown && !measuring,
                  delay: delay,
                  still: still,
                ),
                if (measuring) CheckSpinner(still: still),
              ],
            ),
            SizedBox(width: 10.w),
            Flexible(
              child: AnimatedDefaultTextStyle(
                duration: still ? Duration.zero : InsightsStyle.motion,
                style: InsightsStyle.item(color: color),
                child: Text(
                  text.toUpperCase(),
                  textDirection: localeTextDirection(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return TvFocusable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6.r),
      child: row,
    );
  }
}
