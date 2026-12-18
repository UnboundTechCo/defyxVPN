import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// A round shield button that opens the Insights screen.
///
/// Temporary: sits at the home screen's top right until the screen's
/// final place (nav bar or elsewhere) is decided.
class InsightsShortcut extends StatelessWidget {
  const InsightsShortcut({super.key});

  static const double size = 36;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).insightsTitle,
      child: TvFocusable(
        shape: BoxShape.circle,
        onTap: () => context.go(DefyxVPNRoutes.insights.route),
        child: Container(
          width: size.w,
          height: size.w,
          decoration: const BoxDecoration(
            color: Color(0x33FFFFFF),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.shield_outlined, size: 20.w, color: Colors.white),
        ),
      ),
    );
  }
}
