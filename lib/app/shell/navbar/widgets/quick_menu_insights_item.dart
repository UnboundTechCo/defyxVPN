import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/quick_menu_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The quick menu's way to the Insights screen.
class QuickMenuInsightsItem extends StatelessWidget {
  const QuickMenuInsightsItem({super.key});

  @override
  Widget build(BuildContext context) {
    return QuickMenuItem(
      title: AppLocalizations.of(context).insightsTitle,
      leadingIcon: Icon(Icons.shield_outlined, size: 18.w, color: Colors.black),
      onTap: () {
        final router = GoRouter.of(context);
        Navigator.of(context).pop();
        router.go(DefyxVPNRoutes.insights.route);
      },
    );
  }
}
