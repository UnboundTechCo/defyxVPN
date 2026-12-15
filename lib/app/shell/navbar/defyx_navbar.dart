import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_dialog.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

class DefyxNavBar extends ConsumerStatefulWidget {
  const DefyxNavBar({super.key});

  @override
  ConsumerState<DefyxNavBar> createState() => _DefyxNavBarState();
}

class _DefyxNavBarState extends ConsumerState<DefyxNavBar> {
  late FocusNode _speedTestFocusNode;
  late FocusNode _homeFocusNode;
  late FocusNode _settingsFocusNode;
  late FocusNode _premiumFocusNode;
  late FocusNode _infoBtnFocusNode;

  @override
  void initState() {
    super.initState();
    _speedTestFocusNode = FocusNode();
    _homeFocusNode = FocusNode();
    _settingsFocusNode = FocusNode();
    _premiumFocusNode = FocusNode();
    _infoBtnFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _speedTestFocusNode.dispose();
    _homeFocusNode.dispose();
    _settingsFocusNode.dispose();
    _premiumFocusNode.dispose();
    _infoBtnFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location == DefyxVPNRoutes.premiumMarketplace.route) {
      return const SizedBox.shrink();
    }

    final currentScreen = _getCurrentScreenFromLocation(location);
    final settingsLoading = ref.watch(settingsLoadingProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: NavBarMetrics.bottomPadding.h),
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            alignment: Alignment.centerLeft,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: NavBarMetrics.barLeft(constraints.maxWidth),
                ),
                child: Container(
                  width: NavBarMetrics.barWidth.w,
                  height: NavBarMetrics.barHeight(Theme.of(context).platform),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  // The same order in RTL and LTR locales.
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        DefyxNavItem(
                          screen: AppScreen.speedTest,
                          icon: "speed",
                          current: currentScreen,
                          onTap: () => _go(DefyxVPNRoutes.speedTest),
                          focusNode: _speedTestFocusNode,
                        ),
                        DefyxNavItem(
                          screen: AppScreen.premium,
                          icon: "crown_outline",
                          current: currentScreen,
                          onTap: () => _go(DefyxVPNRoutes.premium),
                          focusNode: _premiumFocusNode,
                        ),
                        DefyxNavItem(
                          screen: AppScreen.home,
                          icon: "chield",
                          current: currentScreen,
                          onTap: () => _go(DefyxVPNRoutes.main),
                          focusNode: _homeFocusNode,
                        ),
                        DefyxNavItem(
                          screen: AppScreen.settings,
                          icon: "settings",
                          isLoading: settingsLoading,
                          current: currentScreen,
                          onTap: () => _go(DefyxVPNRoutes.settings),
                          focusNode: _settingsFocusNode,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: NavBarMetrics.infoButtonMargin.w,
                child: NavInfoButton(
                  focusNode: _infoBtnFocusNode,
                  onTap: () => _showShareDialog(context, ref),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _go(DefyxVPNRoutes route) => context.go(route.route);

  AppScreen _getCurrentScreenFromLocation(String location) {
    if (location.startsWith(DefyxVPNRoutes.settings.route)) {
      return AppScreen.settings;
    }
    if (location.startsWith(DefyxVPNRoutes.premium.route)) {
      return AppScreen.premium;
    }
    switch (location) {
      case '/main':
        return AppScreen.home;
      case '/speedTest':
        return AppScreen.speedTest;
      default:
        return AppScreen.home;
    }
  }

  void _showShareDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.read(currentScreenProvider.notifier).state = AppScreen.share;
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: l10n.quickMenu,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const QuickMenuDialog();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.8, end: 1.0).animate(curvedAnimation),
            alignment: Alignment.bottomRight,
            child: child,
          ),
        );
      },
    ).then((_) {
      ref.read(currentScreenProvider.notifier).state = AppScreen.home;
    });
  }
}
