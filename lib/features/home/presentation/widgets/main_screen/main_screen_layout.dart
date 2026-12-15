import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_button.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_game.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/header_section.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/ad_box_geometry.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/dino_game_box.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_ad_box.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tips_slider.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The main screen's page: header, shield, ad box or dino game, the
/// header shadow and the tips card.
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

  @override
  Widget build(BuildContext context) {
    final connectionButtonTop = 130.h;
    final adBox = adBoxGeometry(
      shieldTip: connectionButtonTop + ConnectionButton.shieldBottom,
      shieldSize: ConnectionButton.shieldSize,
      screenHeight: MediaQuery.sizeOf(context).height,
      topPadding: MediaQuery.paddingOf(context).top,
      navBarCovered: NavBarMetrics.coveredHeight(context),
      gap: 8.h,
      fullHeight: 280.h,
      minHeight: 200.h,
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
            // Sits a fixed gap above the nav bar on every device.
            if (showTips)
              Positioned(
                left: 24.w,
                right: 24.w,
                bottom: NavBarMetrics.coveredHeight(context) + 15.h,
                child: const TipsSlider(),
              ),
          ],
        ),
      ),
    );
  }
}
