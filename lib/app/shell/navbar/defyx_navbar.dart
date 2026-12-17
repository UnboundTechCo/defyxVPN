import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_launcher.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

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
  late FocusNode _assistantFocusNode;
  late FocusNode _infoBtnFocusNode;

  @override
  void initState() {
    super.initState();
    _speedTestFocusNode = FocusNode();
    _homeFocusNode = FocusNode();
    _settingsFocusNode = FocusNode();
    _premiumFocusNode = FocusNode();
    _assistantFocusNode = FocusNode();
    _infoBtnFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _speedTestFocusNode.dispose();
    _homeFocusNode.dispose();
    _settingsFocusNode.dispose();
    _premiumFocusNode.dispose();
    _assistantFocusNode.dispose();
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
    // The Defyx Assistant chat; TV reaches support through the quick menu.
    final withAssistant = !TvSupport.isTv;
    final items = withAssistant ? 5 : 4;
    final itemSize = NavBarMetrics.itemSizeFor(items);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: NavBarMetrics.bottomPadding.h),
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            alignment: Alignment.centerLeft,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: NavBarMetrics.barLeft(
                    constraints.maxWidth,
                    items: items,
                  ),
                ),
                child: Container(
                  width: NavBarMetrics.barWidthFor(items).w,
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
                          size: itemSize,
                        ),
                        DefyxNavItem(
                          screen: AppScreen.premium,
                          icon: "crown_outline",
                          current: currentScreen,
                          onTap: () => _go(DefyxVPNRoutes.premium),
                          focusNode: _premiumFocusNode,
                          size: itemSize,
                        ),
                        DefyxNavItem(
                          screen: AppScreen.home,
                          icon: "chield",
                          current: currentScreen,
                          onTap: () => _go(DefyxVPNRoutes.main),
                          focusNode: _homeFocusNode,
                          size: itemSize,
                        ),
                        if (withAssistant)
                          DefyxNavItem(
                            screen: AppScreen.assistant,
                            icon: "support",
                            current: currentScreen,
                            onTap: () => _go(DefyxVPNRoutes.assistant),
                            focusNode: _assistantFocusNode,
                            size: itemSize,
                          ),
                        DefyxNavItem(
                          screen: AppScreen.settings,
                          icon: "settings",
                          isLoading: settingsLoading,
                          current: currentScreen,
                          onTap: () => _go(DefyxVPNRoutes.settings),
                          focusNode: _settingsFocusNode,
                          size: itemSize,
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
                  onTap: () => showQuickMenu(context, ref),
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
    if (location.startsWith(DefyxVPNRoutes.assistant.route)) {
      return AppScreen.assistant;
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
}
