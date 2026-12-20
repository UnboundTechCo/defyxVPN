import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_entrance.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_header.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_premium_note.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_usage.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_checklist.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/shield_control.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:defyx_vpn/features/vpn/application/security_report_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How safe the connection is now, and how the VPN did on this device in
/// the last two weeks (Figma "Insights"). The shield connects while the VPN
/// is off; every part explains itself when tapped.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(
      conn.connectionStateProvider.select((s) => s.status),
    );
    final inputs = _securityInputs(ref, status);
    final summary = ref.watch(insightsHistoryEnabledProvider)
        ? ref.watch(insightsSummaryProvider).valueOrNull
        : null;
    final side = InsightsStyle.sidePadding;
    return MainScreenBackground(
      tone: BackgroundTone.insights,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 393.w),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                side,
                20.h,
                side,
                NavBarMetrics.coveredHeight(context) + 16.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const InsightsEntrance(
                    order: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [InsightsHeader(), InsightsPremiumNote()],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  InsightsEntrance(
                    order: 1,
                    // The shield and the checks keep their sides in every
                    // locale, as menus do.
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: [
                          ShieldControl(secure: inputs.isSecure),
                          Expanded(
                            child: Align(
                              alignment: const Alignment(0.7, 0),
                              child: SecurityChecklist(inputs: inputs),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (summary != null) ...[
                    SizedBox(height: 30.h),
                    InsightsUsage(summary: summary, order: 2),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The checks' inputs. The exit country and the core's report are only
  /// asked for while connected, as the home screen does.
  SecurityInputs _securityInputs(WidgetRef ref, conn.ConnectionStatus status) {
    final connected = status == conn.ConnectionStatus.connected;
    final exit = connected ? ref.watch(flagProvider) : null;
    final report = connected ? ref.watch(securityReportProvider) : null;
    return SecurityInputs(
      status: status,
      report: report?.valueOrNull ?? SecurityReport.unmeasured,
      // Asking again for an incomplete report keeps the answers shown.
      reportPending: report != null && report.isLoading && !report.isRefreshing,
      exitCountry: exit?.valueOrNull,
      homeCountry: ref.watch(homeCountryProvider).valueOrNull,
      exitPending: exit?.isLoading ?? false,
    );
  }
}
