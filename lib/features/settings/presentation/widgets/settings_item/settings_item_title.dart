import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/marketplace_info_sheet.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/method_title.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A settings row's title with its badges, info icon and caption.
class SettingsItemTitle extends StatelessWidget {
  /// The premium badge, which opens the method's usage and server jump.
  static const premiumBadgeKey = Key('settings-item-premium-badge');

  const SettingsItemTitle({
    super.key,
    required this.item,
    this.titleOverride,
    this.caption,
    this.compact = false,
    this.leading,
  });

  final SettingsItem item;
  final String? titleOverride;
  final String? caption;
  final bool compact;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    // Badges follow the method's section, not its flags: the backend still
    // marks free rewards isMarket for older apps.
    final section = item.section;
    final isPremium = section == MethodSection.premium;
    final isMarket = section == MethodSection.market;
    // A premium method's usage and server jump open from its premium badge
    // and, inside a plan, from each location's info icon. The SOS backup has
    // no subscription link to show them for.
    final showsUsage = isPremium && !(compact && item.isSos);

    return _withCaption(
      Row(
        // align center
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 7.w,
        children: [
          if (leading != null)
            // Faded with the title when the row is off.
            Opacity(opacity: item.isAccessible ? 1 : 0.4, child: leading),
          // The info icons are touch-only; D-pad users see the
          // description under the list instead.
          if (isPremium && !compact)
            InkWell(
              key: premiumBadgeKey,
              canRequestFocus: false,
              child: AppIcons.premium(height: 18, width: 18),
              onTap: () => MarketplaceInfoSheet.show(context, item),
            ),
          if (isMarket && !compact)
            InkWell(
              canRequestFocus: false,
              child: AppIcons.market(height: 18, width: 18),
              onTap: () => ToastUtil.showToast(item.description ?? ""),
            ),
          Flexible(
            fit: showsUsage ? FlexFit.tight : FlexFit.loose,
            child: Text(
              methodTitle(titleOverride ?? item.title),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 17.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: FontWeight.w400,
                color: item.isAccessible ? Colors.white : Colors.grey[600],
              ),
            ),
          ),
          if (showsUsage && compact)
            Padding(
              padding: EdgeInsetsDirectional.only(end: 12.w),
              child: _infoIcon(
                onTap: () => MarketplaceInfoSheet.show(context, item),
              ),
            )
          // Not for Premium, whose badge says what it is.
          else if (!compact &&
              !isPremium &&
              item.description != null &&
              item.description!.isNotEmpty)
            _infoIcon(onTap: () => ToastUtil.showToast(item.description ?? "")),
        ],
      ),
    );
  }

  Widget _withCaption(Widget titleRow) {
    if (caption == null) return titleRow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        titleRow,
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

  Widget _infoIcon({required VoidCallback onTap}) {
    return InkWell(
      canRequestFocus: false,
      onTap: onTap,
      child: AppIcons.info(
        height: 22,
        width: 20,
        colorFilter: const ColorFilter.mode(Color(0xFF8C8C8C), BlendMode.srcIn),
      ),
    );
  }
}
