import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "Defyx is / yours to trust", a size up from the home header. The shield
/// and the checks under it say whether the connection is secure.
class InsightsHeader extends StatelessWidget {
  const InsightsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = (AppTheme.statusHeadlineFontSize * 1.25).sp;
    final style = TextStyle(
      fontSize: size,
      fontFamily: AppTheme.fontFamily,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      height: 1.2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            // The logo text reads the same way in every locale.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                l10n.headerTitleFirst + l10n.headerTitleRest,
                style: style.copyWith(
                  fontWeight: FontWeight.w700,
                  color: InsightsStyle.headline,
                ),
              ),
            ),
            if (l10n.insightsHeadlineIs.isNotEmpty) ...[
              SizedBox(width: size * 0.25),
              Text(l10n.insightsHeadlineIs, style: style),
            ],
          ],
        ),
        Text(
          l10n.insightsHeadlineTrust,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ],
    );
  }
}
