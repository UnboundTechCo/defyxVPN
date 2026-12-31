import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

/// The web view's bar: a close button and [title].
PreferredSizeWidget webViewAppBar(
  BuildContext context,
  String title, {
  bool autofocusClose = false,
}) => AppBar(
  backgroundColor: AppColors.primary,
  foregroundColor: Colors.white,
  elevation: 0,
  centerTitle: true,
  leading: IconButton(
    tooltip: AppLocalizations.of(context).close,
    autofocus: autofocusClose,
    icon: const Icon(Icons.close, color: Colors.white),
    onPressed: () => Navigator.of(context).pop(),
  ),
  title: Text(
    title,
    style: TextStyle(
      color: Colors.white,
      fontSize: 20.sp,
      fontWeight: FontWeight.w600,
    ),
  ),
  // White icons on the bar's dark green.
  systemOverlayStyle: AppTheme.lightSystemBarIcons,
);

/// Shown on desktop while the page opens in the browser.
class OpeningInBrowserBody extends StatelessWidget {
  const OpeningInBrowserBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16.h),
          Text(
            'Opening in browser...',
            style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
