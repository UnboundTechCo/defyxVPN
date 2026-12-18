import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/insights/domain/speed_record.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The latest speed tests, newest first, or a way to run one.
class SpeedHistoryCard extends StatelessWidget {
  const SpeedHistoryCard({super.key, required this.speeds});

  static const int shown = 3;

  final List<SpeedRecord> speeds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InsightsCard(
      title: l10n.insightsSpeedTests,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (speeds.isEmpty)
            Text(
              l10n.insightsNoSpeedTests,
              style: InsightsStyle.item(color: Colors.white70),
            ),
          // Numbers and units read left to right in every locale.
          for (final speed in speeds.take(shown))
            Directionality(
              textDirection: TextDirection.ltr,
              child: _SpeedRow(speed),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: InsightsLink(
              text: l10n.insightsRunSpeedTest,
              onTap: () => context.go(DefyxVPNRoutes.speedTest.route),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedRow extends StatelessWidget {
  const _SpeedRow(this.speed);

  final SpeedRecord speed;

  @override
  Widget build(BuildContext context) {
    final style = InsightsStyle.item().copyWith(fontSize: 11.sp);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Icon(Icons.arrow_downward, size: 12.w, color: InsightsStyle.bar),
          Text(' ${speed.download.toStringAsFixed(1)}', style: style),
          SizedBox(width: 8.w),
          Icon(Icons.arrow_upward, size: 12.w, color: InsightsStyle.bar),
          Text(' ${speed.upload.toStringAsFixed(1)} Mbps', style: style),
          const Spacer(),
          Text(
            '${speed.ping} ms',
            style: style.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
