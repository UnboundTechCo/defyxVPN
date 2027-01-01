import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/domain/traffic.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/chart_date.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/chart_tooltip.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/data_use_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_day.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Two bars for each day, oldest left: what the apps sent and what they
/// received. The pill has the selected day's sum; a tap selects another day,
/// today is selected at first.
class WeeklyUsageChart extends StatefulWidget {
  const WeeklyUsageChart({
    super.key,
    required this.week,
    required this.connected,
    this.amounts = true,
  });

  final List<({DateTime day, Traffic traffic})> week;
  final bool connected;

  /// Whether the pill shows.
  final bool amounts;

  @override
  State<WeeklyUsageChart> createState() => _WeeklyUsageChartState();
}

class _WeeklyUsageChartState extends State<WeeklyUsageChart> {
  late int _selected = widget.week.length - 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final week = widget.week;
    final most = week.fold(
      0,
      (m, d) => math.max(m, math.max(d.traffic.up, d.traffic.down)),
    );
    final height = 68.h;
    final still = InsightsStyle.still(context);
    // Oldest to newest, left to right, in every locale.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: still ? Duration.zero : const Duration(seconds: 1),
        curve: InsightsStyle.curve,
        builder: (context, grow, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                for (final (i, (:day, :traffic)) in week.indexed)
                  Expanded(
                    child: WeeklyUsageDay(
                      height: height,
                      up: most == 0 ? 0 : traffic.up / most * grow,
                      down: most == 0 ? 0 : traffic.down / most * grow,
                      upload: InsightsStyle.upload(connected: widget.connected),
                      dimmed: widget.connected
                          ? Colors.white70
                          : InsightsStyle.dayLabel,
                      day: chartDate(context, day, 'd', '${day.day}'),
                      month: chartDate(
                        context,
                        day,
                        'MMM',
                        '${day.month}',
                      ).toLowerCase(),
                      selected: i == _selected && widget.amounts,
                      label: _spoken(l10n, day, traffic),
                      onTap: () => setState(() => _selected = i),
                    ),
                  ),
              ],
            ),
            if (widget.amounts && most > 0) _pill(l10n, most, height, grow),
          ],
        ),
      ),
    );
  }

  String _spoken(AppLocalizations l10n, DateTime day, Traffic traffic) {
    final date = chartDate(context, day, 'MMMd', '${day.month}/${day.day}');
    String part(String name, int bytes) =>
        '${name.toLowerCase()} ${DataUseCard.amount(l10n, bytes)}';
    return '$date: ${part(l10n.upload, traffic.up)}, '
        '${part(l10n.download, traffic.down)}';
  }

  /// Over the selected day's taller bar, as far as the chart's sides and
  /// top allow.
  Widget _pill(AppLocalizations l10n, int most, double height, double grow) {
    final traffic = widget.week[_selected].traffic;
    final tall = math.max(traffic.up, traffic.down) / most * height;
    final days = widget.week.length;
    return Positioned(
      left: 0,
      right: 0,
      top: math.max(0, height - tall - ChartTooltip.height + 3.h),
      child: IgnorePointer(
        child: Opacity(
          // It shows once the bars have nearly grown.
          opacity: ((grow - 0.6) / 0.4).clamp(0.0, 1.0),
          child: CustomSingleChildLayout(
            delegate: _Over((_selected + 0.5) / days),
            child: ChartTooltip(
              icon: Icons.swap_vert_rounded,
              text: DataUseCard.amount(l10n, traffic.total),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centers the child at [x] of the width, but never past its sides.
class _Over extends SingleChildLayoutDelegate {
  const _Over(this.x);

  final double x;

  @override
  Size getSize(BoxConstraints constraints) =>
      Size(constraints.maxWidth, ChartTooltip.height);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(Size(constraints.maxWidth, ChartTooltip.height));

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (x * size.width - childSize.width / 2).clamp(
      0.0,
      math.max(0.0, size.width - childSize.width),
    ),
    0,
  );

  @override
  bool shouldRelayout(_Over oldDelegate) => x != oldDelegate.x;
}
