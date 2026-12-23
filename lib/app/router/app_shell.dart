import 'package:defyx_vpn/app/router/shell_back_handler.dart';
import 'package:defyx_vpn/app/shell/navbar/defyx_navbar.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/ads/application/ad_director_provider.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What surrounds the main screens: the page at [location] ([child]), with
/// the Defyx Assistant and the nav bar over it.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return ShellBackHandler(
      child: Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            child,
            // The Defyx Assistant's button and chat, on the home screen only.
            Positioned.fill(
              child: Consumer(
                builder: (context, ref, _) {
                  final visible =
                      NavBarMetrics.hasAssistantButton &&
                      location == DefyxVPNRoutes.main.route;
                  return AssistantLayer(
                    visible: visible,
                    keyboardOpen: isKeyboardOpen,
                    adShowing: visible && ref.watch(hasActiveAdProvider),
                  );
                },
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Visibility(
                visible: !isKeyboardOpen,
                maintainState: true,
                child: const DefyxNavBar(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
