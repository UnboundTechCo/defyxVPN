import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_loading.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/nav_bar_tabs.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_launcher.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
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
  late FocusNode _insightsFocusNode;
  late FocusNode _premiumFocusNode;
  late FocusNode _infoBtnFocusNode;

  @override
  void initState() {
    super.initState();
    _speedTestFocusNode = FocusNode();
    _homeFocusNode = FocusNode();
    _settingsFocusNode = FocusNode();
    _insightsFocusNode = FocusNode();
    _premiumFocusNode = FocusNode();
    _infoBtnFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _speedTestFocusNode.dispose();
    _homeFocusNode.dispose();
    _settingsFocusNode.dispose();
    _insightsFocusNode.dispose();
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
    final settingsLoading = ref.watch(flowlineLoadingProvider);
    // The quick menu sets the screen to `share` while it is open.
    final menuOpen = ref.watch(currentScreenProvider) == AppScreen.share;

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
                  width: NavBarMetrics.barWidthIn(constraints.maxWidth),
                  height: NavBarMetrics.barHeight(Theme.of(context).platform),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  // The same order in RTL and LTR locales.
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: NavBarMetrics.barPadding.w,
                      ),
                      child: NavBarTabs(
                        vpnSelected: currentScreen == AppScreen.home,
                        vpn: (expansion) => DefyxNavItem(
                          screen: AppScreen.home,
                          name: AppLocalizations.of(context).navVpn,
                          icon: "nav_vpn",
                          label: AppLocalizations.of(context).navVpn,
                          expansion: expansion,
                          current: currentScreen,
                          outlined: menuOpen,
                          onTap: () => _go(DefyxVPNRoutes.main),
                          focusNode: _homeFocusNode,
                        ),
                        tabs: [
                          DefyxNavItem(
                            screen: AppScreen.settings,
                            name: AppLocalizations.of(context).settings,
                            icon: "nav_preference",
                            isLoading: settingsLoading,
                            current: currentScreen,
                            outlined: menuOpen,
                            onTap: () => _go(DefyxVPNRoutes.settings),
                            focusNode: _settingsFocusNode,
                          ),
                          if (AppFeatures.insights)
                            DefyxNavItem(
                              screen: AppScreen.insights,
                              name: AppLocalizations.of(context).insightsTitle,
                              icon: "nav_insights",
                              current: currentScreen,
                              outlined: menuOpen,
                              onTap: () => _go(DefyxVPNRoutes.insights),
                              focusNode: _insightsFocusNode,
                            ),
                          DefyxNavItem(
                            screen: AppScreen.speedTest,
                            name: AppLocalizations.of(context).speedTest,
                            icon: "nav_speed",
                            current: currentScreen,
                            outlined: menuOpen,
                            onTap: () => _go(DefyxVPNRoutes.speedTest),
                            focusNode: _speedTestFocusNode,
                          ),
                          DefyxNavItem(
                            screen: AppScreen.premium,
                            name: AppLocalizations.of(context).premiumTitle,
                            icon: "nav_premium",
                            current: currentScreen,
                            outlined: menuOpen,
                            // Over the current screen; its × comes back.
                            onTap: () =>
                                context.push(DefyxVPNRoutes.premium.route),
                            focusNode: _premiumFocusNode,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: NavBarMetrics.infoButtonMargin.w,
                child: NavInfoButton(
                  focusNode: _infoBtnFocusNode,
                  menuOpen: menuOpen,
                  onOpenMenu: () => showQuickMenu(context, ref),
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
      case '/insights':
        return AppScreen.insights;
      default:
        return AppScreen.home;
    }
  }
}
