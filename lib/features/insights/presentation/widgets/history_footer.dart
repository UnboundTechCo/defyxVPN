import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Where the history is kept, and a link that deletes it once the toast
/// it brings up (Figma "Insights - Toast") is confirmed.
class HistoryFooter extends StatelessWidget {
  const HistoryFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          l10n.insightsPrivacyNote,
          textAlign: TextAlign.center,
          style: InsightsStyle.sectionLabel().copyWith(
            letterSpacing: 0,
            fontSize: 12.sp,
          ),
        ),
        InsightsLink(
          text: l10n.insightsClearHistory,
          onTap: () {
            final container = ProviderScope.containerOf(context, listen: false);
            ToastUtil.confirm(
              l10n,
              l10n.insightsClearConfirm,
              onConfirm: () => clearInsightsHistory(container),
            );
          },
        ),
      ],
    );
  }
}
