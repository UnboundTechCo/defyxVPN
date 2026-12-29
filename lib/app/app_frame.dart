import 'package:defyx_vpn/app/desktop/desktop_column.dart';
import 'package:defyx_vpn/app/desktop/desktop_fit.dart';
import 'package:defyx_vpn/app/router/dpad_shell_page.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/dpad_traversal_policy.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// D-pad/keyboard traversal for the whole app. Content focused inside a
/// shell page is kept clear of the floating nav bar.
final FocusTraversalPolicy _dpadTraversalPolicy = DpadTraversalPolicy(
  bottomObstruction: (context) => DpadShellPage.contains(context)
      ? NavBarMetrics.coveredHeight(context)
      : 0,
);

/// The ScreenUtil design size for a screen of [size]: phone, tablet,
/// large tablet or desktop; in a desktop window, see [DesktopFit].
Size appDesignSize(Size size, {double pixelRatio = 1}) {
  if (DesktopFit.applies) {
    return DesktopFit.designSize(size, pixelRatio: pixelRatio);
  }
  final isTablet = size.width > 600;
  final isLargeTablet = size.width > 900;
  final isDesktop = size.width > 1200;

  if (isDesktop) return const Size(1440, 900);
  if (isLargeTablet) return const Size(1024, 768);
  if (isTablet) return const Size(768, 1024);
  return const Size(393, 852);
}

/// Wraps every route: fixed text scale, dark system bar icons, D-pad
/// traversal and, on desktop, the column the app is drawn in.
Widget appFrameBuilder(BuildContext context, Widget? child) {
  return MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.darkSystemBarIcons,
      child: FocusTraversalGroup(
        policy: _dpadTraversalPolicy,
        child: DesktopColumn(child: child ?? const SizedBox.shrink()),
      ),
    ),
  );
}
