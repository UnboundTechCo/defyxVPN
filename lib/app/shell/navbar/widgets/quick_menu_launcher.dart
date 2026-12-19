import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the quick menu (the nav bar's info button) over the screen, growing
/// out of the bottom corner.
void showQuickMenu(BuildContext context, WidgetRef ref) {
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
