import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/activity_chart.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_header.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_checklist.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_shield.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/top_list_card.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How safe the connection is now, and how the VPN was used in the last two
/// weeks: time connected per day, top methods and top exit countries.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(conn.connectionStateProvider).status;
    final summary = ref.watch(insightsSummaryProvider).valueOrNull;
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const InsightsHeader(),
                  SizedBox(height: 24.h),
                  Row(
                    children: [
                      SecurityShield(secure: status.isSecure),
                      SizedBox(width: 24.w),
                      Expanded(
                        child: SecurityChecklist(passed: status.passedChecks),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  if (summary != null) _Usage(summary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Usage extends StatelessWidget {
  const _Usage(this.summary);

  final InsightsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        ActivityChart(summary: summary),
        SizedBox(height: 24.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TopListCard(
                title: l10n.insightsTopProtocols,
                entries: summary.topProtocols,
                otherName: l10n.insightsOther,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: TopListCard(
                title: l10n.insightsTopLocations,
                entries: summary.topLocations,
                otherName: l10n.insightsOther,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
