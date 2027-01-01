import 'package:defyx_vpn/features/insights/application/live_data_provider.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/data_use_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/traffic_curves.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/usage_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the apps sent and received in the last minute: a curve for each, and
/// how much it was.
class LiveDataCard extends ConsumerWidget {
  const LiveDataCard({super.key, required this.connected});

  /// Whether the page has its connected (green) background.
  final bool connected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveDataProvider);
    final upload = InsightsStyle.upload(connected: connected);
    final total = live.total;
    return UsagePanel(
      title: l10n.insightsLiveData,
      info: l10n.insightsLiveDataInfo,
      child: Column(
        children: [
          SizedBox(
            height: 56.h,
            width: double.infinity,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: TrafficCurves(live.steps, upload: upload),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Amount(upload, DataUseCard.amount(l10n, total.up), l10n.upload),
              SizedBox(width: 6.w),
              _Amount(
                InsightsStyle.download,
                DataUseCard.amount(l10n, total.down),
                l10n.download,
              ),
            ],
          ),
        ],
      ),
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
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: '${name.toLowerCase()}: $amount',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            Container(
              width: 7.w,
              height: 7.w,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            SizedBox(width: 5.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(amount, style: InsightsStyle.item(size: 11)),
                Text(
                  name,
                  style: InsightsStyle.item(color: Colors.white70, size: 8),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
