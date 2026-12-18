import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/connect_prompt.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_header.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_usage.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_checklist.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_shield.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How safe the connection is now, and how the VPN did on this device in
/// the last week.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(conn.connectionStateProvider).status;
    final inputs = _securityInputs(ref, status);
    final summary = ref.watch(insightsHistoryEnabledProvider)
        ? ref.watch(insightsSummaryProvider).valueOrNull
        : null;
    return MainScreenBackground(
      tone: status.backgroundTone,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 393.w),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24.w,
                45.h,
                24.w,
                NavBarMetrics.coveredHeight(context) + 16.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InsightsHeader(secure: inputs.isSecure),
                  SizedBox(height: 24.h),
                  Row(
                    children: [
                      SecurityShield(secure: inputs.isSecure),
                      SizedBox(width: 24.w),
                      Expanded(child: SecurityChecklist(inputs: inputs)),
                    ],
                  ),
                  if (_canConnect(status)) ...[
                    SizedBox(height: 20.h),
                    const ConnectPrompt(),
                  ],
                  SizedBox(height: 24.h),
                  if (summary != null) InsightsUsage(summary: summary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The checks' inputs. The exit country is only asked for while
  /// connected, as the home screen does.
  SecurityInputs _securityInputs(WidgetRef ref, conn.ConnectionStatus status) {
    final connected = status == conn.ConnectionStatus.connected;
    final ping = ref.watch(pingProvider).replaceAll(RegExp(r'[^0-9]'), '');
    return SecurityInputs(
      status: status,
      pingMs: connected ? int.tryParse(ping) ?? 0 : 0,
      exitCountry: connected ? ref.watch(flagProvider).valueOrNull : null,
      homeCountry: ref.watch(homeCountryProvider).valueOrNull,
    );
  }

  bool _canConnect(conn.ConnectionStatus status) =>
      status == conn.ConnectionStatus.disconnected ||
      status == conn.ConnectionStatus.error ||
      status == conn.ConnectionStatus.noInternet;
}
