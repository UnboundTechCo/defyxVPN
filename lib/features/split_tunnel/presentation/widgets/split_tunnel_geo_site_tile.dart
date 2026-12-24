import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One country of the Country tab: flag, names, how many sites, and the
/// switch that picks it. The row keeps its English layout in RTL languages;
/// only the text follows the language.
class SplitTunnelGeoSiteTile extends StatelessWidget {
  final GeoSiteList list;
  final bool isSelected;
  final VoidCallback onToggle;

  const SplitTunnelGeoSiteTile({
    super.key,
    required this.list,
    required this.isSelected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final l10n = AppLocalizations.of(context);
    final details = [
      if (list.nativeName.isNotEmpty && list.nativeName != list.name) list.name,
      l10n.splitTunnelGeoSitesCount(list.addresses.length),
    ].join(' · ');

    // One focus stop per country for the remote: OK toggles the switch.
    return TvFocusable(
      onTap: onToggle,
      handleTaps: false,
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: onToggle,
        canRequestFocus: false,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                SizedBox(
                  width: 30.r,
                  child: Text(list.flag, style: TextStyle(fontSize: 24.sp)),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(list.displayName, textDirection, 17.sp, true),
                      _line(details, textDirection, 13.sp, false),
                    ],
                  ),
                ),
                DefyxSwitch(
                  value: isSelected,
                  onChanged: (_) => onToggle(),
                  focusable: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(
    String text,
    TextDirection textDirection,
    double fontSize,
    bool isTitle,
  ) {
    return Text(
      text,
      textDirection: textDirection,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: fontSize,
        fontFamily: AppTheme.fontFamily,
        fontWeight: FontWeight.w400,
        color: isTitle ? Colors.white : Colors.grey[400],
      ),
    );
  }
}
