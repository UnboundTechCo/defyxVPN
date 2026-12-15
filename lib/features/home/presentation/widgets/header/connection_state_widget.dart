import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/state_specific_widget.dart';

class ConnectionStateWidget extends ConsumerWidget {
  final VoidCallback? onPingRefresh;

  const ConnectionStateWidget({super.key, this.onPingRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionState = ref.watch(connectionStateProvider);
    final stateInfo = _getConnectionStateInfo(context, connectionState.status);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.2),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey<String>(connectionState.status.name),
        alignment: AlignmentDirectional.centerStart,
        child: StateSpecificWidget(
          status: connectionState.status,
          text: stateInfo.text,
          color: stateInfo.color,
          fontSize: AppTheme.statusHeadlineFontSize.sp,
          onPingRefresh: onPingRefresh,
        ),
      ),
    );
  }

  ({String text, Color color}) _getConnectionStateInfo(
    BuildContext context,
    ConnectionStatus status,
  ) {
    final l10n = AppLocalizations.of(context);
    switch (status) {
      case ConnectionStatus.disconnecting:
        return (text: l10n.statusToStandbyMode, color: Colors.white);
      case ConnectionStatus.loading:
        return (text: l10n.statusPluggingIn, color: Colors.white);
      case ConnectionStatus.connected:
        return (text: l10n.statusPoweredUp, color: const Color(0xFFB2FFB9));
      case ConnectionStatus.analyzing:
        return (text: l10n.statusDoingScience, color: Colors.white);
      case ConnectionStatus.noInternet:
        return (text: l10n.statusExitedMatrix, color: const Color(0xFFFFC0C0));
      case ConnectionStatus.error:
        return (text: l10n.statusSorry, color: Colors.white);
      case ConnectionStatus.coreDown:
        return (text: l10n.statusDXcoreDown, color: Colors.white);
      default:
        return (text: l10n.statusConnectAlready, color: Colors.white);
    }
  }
}
