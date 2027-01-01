import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The Insights screen's colors, sizes and text styles, as Figma "Insights"
/// draws them on a 393-wide screen.
abstract final class InsightsStyle {
  static const Color headline = Color(0xFFFFC927);
  static const Color label = Color(0xFF8E8E93);
  static const Color bar = Color(0xFF0A9396);
  static const Color barSelected = Color(0xFF20FAFF);
  static const Color barTrack = Color(0x0D0A9396);

  /// The top lists' bars. They open low on the screen, where the connected
  /// background is a green so close to [bar] that they all but vanish; the
  /// brighter color stands out anywhere on it.
  static Color shareBar({required bool connected}) =>
      connected ? barSelected : bar;

  /// What the apps sent and what they received. As [shareBar], the first is
  /// brighter on the connected background.
  static Color upload({required bool connected}) =>
      connected ? barSelected : const Color(0xFF17C0C1);
  static const Color download = headline;
  static const Color dayLabel = Color(0xFF9D9D9D);
  static const Color card = Color(0x10FFFFFF);
  static const Color tooltip = Color(0xFFE4E4E4);
  static const Color tooltipText = Color(0xFF282828);

  static const Duration motion = Duration(milliseconds: 400);
  static const Curve curve = Curves.easeOutCubic;

  /// The space at each side of the screen's content, as on every page.
  static double get sidePadding => 24.w;

  /// From the status bar to the headline, as on every page.
  static double get headerTop => 45.h;

  /// How far the parts' labels sit in from the content's edge.
  static double get labelInset => 16.w;

  /// The small upper-case labels over each part.
  static TextStyle sectionLabel() => TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 13.sp,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w400,
    color: label,
    height: 1.2,
  );

  static TextStyle item({Color color = Colors.white, double size = 13}) =>
      TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: size.sp,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.2,
      );

  /// Spoken length of a day, for screen readers: "2h 5m" or "5m".
  static String duration(AppLocalizations l10n, Duration d) => d.inHours == 0
      ? l10n.insightsMinutes(d.inMinutes)
      : l10n.insightsDuration(d.inHours, d.inMinutes % 60);

  /// A day's length on the chart, as hours and minutes: "11:55".
  static String clock(Duration d) =>
      '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}';

  /// Whether to skip animations, as the system asks.
  static bool still(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// A part's upper-case label, set in from the content's edge. With
/// [onInfo] it is a button, marked with an info icon, that explains the part.
class InsightsLabel extends StatelessWidget {
  const InsightsLabel(this.text, {super.key, this.onInfo});

  final String text;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: InsightsStyle.sectionLabel(),
    );
    final inset = EdgeInsets.symmetric(horizontal: InsightsStyle.labelInset);
    if (onInfo == null) return Padding(padding: inset, child: label);
    return Padding(
      padding: inset,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TvFocusable(
          onTap: onInfo,
          borderRadius: BorderRadius.circular(6.r),
          child: Semantics(
            label: AppLocalizations.of(context).insightsAboutPart(text),
            excludeSemantics: true,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: label),
                  SizedBox(width: 6.w),
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14.sp,
                    color: InsightsStyle.label,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small text button.
class InsightsLink extends StatelessWidget {
  const InsightsLink({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: InsightsStyle.barSelected,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      minimumSize: Size(0, 36.h),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(
      text,
      style: InsightsStyle.item(color: InsightsStyle.barSelected),
    ),
  );
}
