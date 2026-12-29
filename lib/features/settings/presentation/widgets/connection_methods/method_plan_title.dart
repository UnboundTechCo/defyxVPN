import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/method_title.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A plan's name with its badges and info icon, and its caption.
class MethodPlanTitle extends StatelessWidget {
  const MethodPlanTitle({
    super.key,
    required this.title,
    this.caption,
    this.isPremium = false,
    this.isMarket = false,
    this.onInfo,
  });

  final String title;
  final String? caption;
  final bool isPremium;
  final bool isMarket;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          spacing: 7.w,
          children: [
            if (isPremium) AppIcons.premium(height: 18, width: 18),
            if (isMarket) AppIcons.market(height: 18, width: 18),
            Flexible(
              child: Text(
                methodTitle(title),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontFamily: AppTheme.fontFamily,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ),
            if (onInfo != null)
              // Touch-only, like the other rows' info icons.
              InkWell(
                canRequestFocus: false,
                onTap: onInfo,
                child: Semantics(
                  button: true,
                  label: AppLocalizations.of(
                    context,
                  ).insightsAboutPart(methodTitle(title)),
                  child: AppIcons.info(
                    height: 22,
                    width: 20,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF8C8C8C),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (caption != null)
          Text(
            caption!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.sp,
              fontFamily: AppTheme.fontFamily,
              color: Colors.grey[500],
            ),
          ),
      ],
    );
  }
}
