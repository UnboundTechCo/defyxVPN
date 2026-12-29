import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Explains the server jump, with its button (a spinner while jumping), or
/// says that there is no other server to jump to.
class MarketplaceJumpCard extends StatelessWidget {
  const MarketplaceJumpCard({
    super.key,
    required this.isJumping,
    required this.canJump,
    required this.onJump,
  });

  final bool isJumping;
  final bool canJump;
  final VoidCallback onJump;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE3E3E3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF8FE3C9),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: AppIcons.jump(width: 26.w, height: 26.w),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              canJump
                  ? l10n.marketplaceInfoJumpDescription
                  : l10n.marketplaceInfoJumpNoServer,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF1A1A1A),
                height: 1.2,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          _button(l10n),
        ],
      ),
    );
  }

  Widget _button(AppLocalizations l10n) {
    const foregroundColor = Color(0xFF1F4D3F);

    return SizedBox(
      height: 41.h,
      child: TextButton(
        onPressed: isJumping || !canJump ? null : onJump,
        style: TextButton.styleFrom(
          minimumSize: Size(60.w, 41.h),
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          backgroundColor: const Color(0xFFF0F0F0),
          disabledBackgroundColor: const Color(0xFFF0F0F0),
          foregroundColor: foregroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
        child: isJumping
            ? SizedBox(
                width: 16.w,
                height: 16.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : Text(
                l10n.marketplaceInfoJump.toUpperCase(),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: AppTheme.fontFamily,
                  fontWeight: FontWeight.w500,
                  color: canJump
                      ? foregroundColor
                      : foregroundColor.withValues(alpha: 0.4),
                ),
              ),
      ),
    );
  }
}
