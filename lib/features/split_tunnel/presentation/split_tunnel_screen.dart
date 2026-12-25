import 'dart:io';

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_addresses_tab.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_desktop_apps_list.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_geo_sites_tab.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_header.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_installed_apps_list.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_mode_selector.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_search_field.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_tab_bar.dart';

class SplitTunnelScreen extends ConsumerStatefulWidget {
  const SplitTunnelScreen({super.key});

  @override
  ConsumerState<SplitTunnelScreen> createState() => _SplitTunnelScreenState();
}

class _SplitTunnelScreenState extends ConsumerState<SplitTunnelScreen> {
  SplitTunnelTab _tab = SplitTunnelTab.addresses;
  String _query = '';

  bool get _listsInstalledApps =>
      Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

  void _selectTab(SplitTunnelTab tab) {
    if (tab == _tab) return;
    setState(() {
      _tab = tab;
      _query = '';
    });
  }

  void _goBack() => context.canPop()
      ? context.pop()
      : context.go(DefyxVPNRoutes.settings.route);

  /// Leaves a tab the new mode no longer offers for the first one.
  void _keepTabOffered(SplitTunnelMode? _, SplitTunnelMode mode) {
    if (!SplitTunnelTab.of(mode).contains(_tab)) {
      _selectTab(SplitTunnelTab.addresses);
    }
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionStateProvider);
    final mode = ref.watch(splitTunnelProvider.select((c) => c.mode));
    ref.listen(splitTunnelProvider.select((c) => c.mode), _keepTabOffered);
    final l10n = AppLocalizations.of(context);
    final bottomSpacing = NavBarMetrics.coveredHeight(context) + 45.h;

    return MainScreenBackground(
      tone: connectionState.status.backgroundTone,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 37.h),
                        SplitTunnelHeader(
                          title: l10n.splitTunnelPreferences,
                          onBack: _goBack,
                        ),
                        SizedBox(height: 30.h),
                        _buildSectionTitle(l10n.settingsSplitTunnel),
                        SplitTunnelModeSelector(
                          selected: mode,
                          onChanged: ref
                              .read(splitTunnelProvider.notifier)
                              .setMode,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: 10.h,
                            left: 14.w,
                            right: 14.w,
                          ),
                          child: Text(
                            l10n.splitTunnelReconnectNote,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: AppTheme.fontFamily,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey[400],
                            ),
                          ),
                        ),
                        SizedBox(height: 24.h),
                        SplitTunnelTabBar(
                          tabs: SplitTunnelTab.of(mode),
                          selected: _tab,
                          onChanged: _selectTab,
                        ),
                        SizedBox(height: 16.h),
                        SplitTunnelSearchField(
                          key: ValueKey(_tab),
                          onChanged: (value) => setState(() => _query = value),
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
                  ),
                  _buildTabContent(),
                  SliverToBoxAdapter(child: SizedBox(height: bottomSpacing)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h, left: 4.w),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontFamily: AppTheme.fontFamily,
          fontWeight: FontWeight.w400,
          color: Colors.grey[400],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_tab) {
      case SplitTunnelTab.addresses:
        return SplitTunnelAddressesTab(query: _query);
      case SplitTunnelTab.apps:
        return _listsInstalledApps
            ? SplitTunnelInstalledAppsList(query: _query)
            : SplitTunnelDesktopAppsList(query: _query);
      case SplitTunnelTab.country:
        return SplitTunnelGeoSitesTab(query: _query);
    }
  }
}
