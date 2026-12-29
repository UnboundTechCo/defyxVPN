import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

const Color _accentColor = Color(0xFFFFC927);
const double _backIconSize = 38;
const double _backTapPadding = 8;
const double _backGlyphInsetRatio = 0.36;

/// The page's back chevron and its title. The chevron sits on the page's
/// start edge, its glyph lined up with the title.
class SplitTunnelHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const SplitTunnelHeader({
    super.key,
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.translate(
          offset: Offset(
            (isRtl ? 1 : -1) *
                (_backTapPadding.r + _backIconSize.sp * _backGlyphInsetRatio),
            0,
          ),
          child: TvFocusRing(
            shape: BoxShape.circle,
            child: Semantics(
              button: true,
              label: AppLocalizations.of(context).back,
              child: InkWell(
                onTap: onBack,
                autofocus: TvSupport.isTv,
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: EdgeInsets.all(_backTapPadding.r),
                  child: Icon(
                    Icons.chevron_left,
                    size: _backIconSize.sp,
                    color: _accentColor,
                  ),
                ),
              ),
            ),
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              fontSize: AppTheme.statusHeadlineFontSize.sp,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
