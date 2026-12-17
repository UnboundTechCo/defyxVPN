import 'dart:math' as math;

import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_button.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_game.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/header_section.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/ad_box_geometry.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/dino_game_box.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_ad_box.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/next_config/next_config_slider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tips_slider.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The main screen's page: header, shield, ad box or dino game, the
/// header shadow, the tips card and the next-config slider. Where the
/// Defyx Assistant's button floats over the nav bar's info button (not on
/// TV), they leave it room: the ad box ends above it, and the tips card and
/// the slider end beside it.
class MainScreenLayout extends StatelessWidget {
  const MainScreenLayout({
    super.key,
    required this.onConnect,
    required this.onSecretTap,
    required this.onPingRefresh,
    required this.dinoGame,
    required this.showAd,
    required this.adsWidget,
    required this.showHeaderShadow,
    required this.showTips,
    required this.showNextConfig,
    required this.onNextConfig,
  });

  final VoidCallback onConnect;
  final VoidCallback onSecretTap;
  final VoidCallback onPingRefresh;

  /// Shown under the header when set (offline, no ad).
  final DinoGame? dinoGame;
  final bool showAd;
  final Widget adsWidget;
  final bool showHeaderShadow;
  final bool showTips;

  /// Whether to offer the next config (connected, with more than one).
  final bool showNextConfig;
  final Future<bool> Function() onNextConfig;

  @override
  Widget build(BuildContext context) {
    final connectionButtonTop = 130.h;
    final nextConfigGap = 12.h;
    final assistant = NavBarMetrics.hasAssistantButton;
    final besideAssistant = assistant
        ? NavBarMetrics.assistantButtonStrip
        : 0.0;
    final adBox = adBoxGeometry(
      shieldTip: connectionButtonTop + ConnectionButton.shieldBottom,
      shieldSize: ConnectionButton.shieldSize,
      screenHeight: MediaQuery.sizeOf(context).height,
      // The window's: this page sits inside the screen's SafeArea, which
      // takes the status bar out of its MediaQuery.
      topPadding: MediaQueryData.fromView(View.of(context)).padding.top,
      navBarCovered: NavBarMetrics.coveredHeight(context),
      gap: 8.h,
      fullHeight: 280.h,
      minHeight: 200.h,
      // Room for the next-config slider over the nav bar, and for the
      // assistant's button: nothing may cover an ad.
      bottomGap: math.max(
        NextConfigSlider.height + 2 * nextConfigGap,
        assistant ? NavBarMetrics.assistantButtonReach + 8.h : 0.0,
      ),
    );
    return Align(
      alignment: Alignment.topCenter,
      // Full height, so the tips card below is placed from the bottom of
      // the screen rather than from the end of the page content.
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 393.w,
          minHeight: double.infinity,
        ),
        child: Stack(
          children: [
            // Never scrolls; it only keeps tall content on short screens
            // from overflowing.
            SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: connectionButtonTop,
                      child: ConnectionButton(onTap: onConnect),
                    ),
                    // Tall enough to hold the ad box, so the Stack does not
                    // clip it or swallow its taps.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: adBox.top + adBox.height,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: 45.h),
                          HeaderSection(
                            onSecretTap: onSecretTap,
                            onPingRefresh: onPingRefresh,
                          ),
                          SizedBox(height: 50.h),
                          SizedBox(height: 0.16.sh),
                          if (dinoGame != null)
                            DinoGameBox(game: dinoGame!)
                          else
                            const SizedBox.shrink(),
                          SizedBox(height: 0.15.sh),
                        ],
                      ),
                    ),
                    Positioned(
                      top: adBox.top,
                      // CRITICAL: Keep AdsWidget in ONE position in the tree to
                      // prevent dispose/recreate cycles.
                      child: MainScreenAdBox(
                        height: adBox.height,
                        visible: showAd,
                        adsWidget: adsWidget,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: HeaderShadow(visible: showHeaderShadow),
            ),
            // Sits a fixed gap above the nav bar on every device; beside
            // the assistant's button, level with its bottom.
            if (showTips)
              Positioned(
                left: 24.w,
                right: assistant ? besideAssistant : 24.w,
                bottom: assistant
                    ? NavBarMetrics.assistantButtonBottom(context)
                    : NavBarMetrics.coveredHeight(context) + 15.h,
                child: const TipsSlider(),
              ),
            Positioned(
              left: assistant ? 24.w : 0,
              right: besideAssistant,
              bottom: NavBarMetrics.coveredHeight(context) + nextConfigGap,
              child: Center(
                child: AnimatedSwitcher(
                  duration: AnimationService().adjustDuration(
                    const Duration(milliseconds: 300),
                  ),
                  child: showNextConfig
                      ? NextConfigSlider(
                          key: const ValueKey('nextConfig'),
                          onNext: onNextConfig,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
