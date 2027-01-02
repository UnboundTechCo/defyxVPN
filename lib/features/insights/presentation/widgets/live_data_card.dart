import 'package:defyx_vpn/features/insights/application/live_data_provider.dart';
import 'package:defyx_vpn/features/insights/domain/live_data.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/data_use_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/live_data_locked.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/premium_lock.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/traffic_curves.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/usage_panel.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the apps sent and received lately. Part of Premium: users known not
/// to have it see a lock instead.
class LiveDataCard extends ConsumerWidget {
  const LiveDataCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locked = ref.watch(premiumStatusProvider) == false;
    return UsagePanel(
      title: l10n.insightsLiveData,
      info: l10n.insightsLiveDataInfo(LiveData.covered.inSeconds),
      cover: locked ? PremiumLock(name: l10n.insightsLiveData) : null,
      child: locked ? const LiveDataLocked() : const _LiveDataChart(),
    );
  }
}

/// A curve for each, and how much it was. Only while it shows is the core
/// asked, so never behind the lock.
class _LiveDataChart extends ConsumerWidget {
  const _LiveDataChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveDataProvider);
    final total = live.total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 3.h),
        SizedBox(
          height: 55.h,
          child: RepaintBoundary(
            child: CustomPaint(painter: TrafficCurves(live.steps)),
          ),
        ),
        SizedBox(height: 14.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              _Amount(
                InsightsStyle.upload,
                DataUseCard.amount(l10n, total.up),
                l10n.upload,
              ),
              SizedBox(width: 10.w),
              _Amount(
                InsightsStyle.download,
                DataUseCard.amount(l10n, total.down),
                l10n.download,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A curve's color, its amount and what it is.
class _Amount extends StatelessWidget {
  const _Amount(this.color, this.amount, this.name);

  final Color color;
  final String amount;
  final String name;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${name.toLowerCase()}: $amount',
    excludeSemantics: true,
    child: Row(
      textDirection: TextDirection.ltr,
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 5.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(amount, style: InsightsStyle.item(size: 10)),
            Text(
              name,
              style: InsightsStyle.item(
                color: InsightsStyle.dayLabel,
                size: 7.5,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
