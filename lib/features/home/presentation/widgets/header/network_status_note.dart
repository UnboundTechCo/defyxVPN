import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_network_status.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// After a connect failed, says when the network is the cause (abroad is
/// cut, or no internet at all), as the core found it.
class NetworkStatusNote extends ConsumerWidget {
  const NetworkStatusNote({super.key});

  /// The note for a connection [status] and the core's [network] status,
  /// or null when there is none to show.
  static String? textFor(
    AppLocalizations l10n,
    ConnectionStatus status,
    CoreNetworkStatus network,
  ) {
    if (status != ConnectionStatus.error) return null;
    return switch (network) {
      CoreNetworkStatus.internationalCut => l10n.networkStatusCut,
      CoreNetworkStatus.offline => l10n.networkStatusOffline,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = textFor(
      AppLocalizations.of(context),
      ref.watch(connectionStateProvider).status,
      ref.watch(coreNetworkStatusProvider),
    );
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: AlignmentDirectional.centerStart,
      child: text == null
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: AppTheme.fontFamily,
                  color: const Color(0xFFFFC0C0),
                ),
              ),
            ),
    );
  }
}
