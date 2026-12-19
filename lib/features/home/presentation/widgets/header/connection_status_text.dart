import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

class ConnectionStatusText extends ConsumerWidget {
  const ConnectionStatusText({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionState = ref.watch(connectionStateProvider);
    final text = _getStatusText(context, connectionState.status);

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: TweenAnimationBuilder<double>(
        key: ValueKey<String>(text),
        duration: const Duration(milliseconds: 300),
        tween: Tween<double>(begin: 0.0, end: 1.0),
        curve: Curves.easeInOut,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.scale(
              scale: 0.9 + (0.1 * value),
              child: Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: AppTheme.statusHeadlineFontSize.sp,
                  fontFamily: AppTheme.fontFamily,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _getStatusText(BuildContext context, ConnectionStatus status) {
    final l10n = AppLocalizations.of(context);
    switch (status) {
      case ConnectionStatus.loading:
      case ConnectionStatus.connected:
      case ConnectionStatus.analyzing:
        return l10n.statusIs;
      case ConnectionStatus.error:
        return l10n.statusFailed;
      case ConnectionStatus.noInternet:
        return l10n.statusHas;
      case ConnectionStatus.disconnecting:
        return l10n.statusIsReturning;
      case ConnectionStatus.coreDown:
        return l10n.statusIsInTrouble;
      default:
        return l10n.statusIsChilling;
    }
  }
}
