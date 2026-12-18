import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "Defyx is / yours to trust" while [secure]; "You're / not protected"
/// otherwise, in the home header's type.
class InsightsHeader extends StatelessWidget {
  const InsightsHeader({super.key, required this.secure});

  final bool secure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lineStyle = TextStyle(
      fontSize: AppTheme.statusHeadlineFontSize.sp,
      fontFamily: AppTheme.fontFamily,
      fontWeight: FontWeight.w400,
      color: Colors.white,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (secure)
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // The logo text reads the same way in every locale.
              Directionality(
                textDirection: TextDirection.ltr,
                child: RichText(
                  text: TextSpan(
                    children: [
                      _logoSpan(l10n.headerTitleFirst, 35, FontWeight.w700),
                      _logoSpan(l10n.headerTitleRest, 32, FontWeight.w400),
                    ],
                  ),
                ),
              ),
              if (l10n.insightsHeadlineIs.isNotEmpty) ...[
                SizedBox(width: 6.w),
                Text(l10n.insightsHeadlineIs, style: lineStyle),
              ],
            ],
          )
        else
          Text(l10n.insightsHeadlineYou, style: lineStyle),
        Text(
          secure
              ? l10n.insightsHeadlineTrust
              : l10n.insightsHeadlineUnprotected,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: secure
              ? lineStyle
              : lineStyle.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  TextSpan _logoSpan(String text, double size, FontWeight weight) => TextSpan(
    text: text,
    style: TextStyle(
      fontSize: size.sp,
      fontFamily: AppTheme.fontFamily,
      fontWeight: weight,
      color: InsightsStyle.headline,
    ),
  );
}
