import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/domain/traffic.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/chart_date.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/chart_tooltip.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/data_use_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/usage_bars.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_day.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Two bars for each day, oldest left: what the apps sent and what they
/// received. The pill by the selected day's bars has their sum; a tap selects
/// another day, today is selected at first.
class WeeklyUsageChart extends StatefulWidget {
  const WeeklyUsageChart({super.key, required this.week});

  final List<({DateTime day, Traffic traffic})> week;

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
    final still = InsightsStyle.still(context);
    // Oldest to newest, left to right, in every locale.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: still ? Duration.zero : const Duration(seconds: 1),
        curve: InsightsStyle.curve,
        builder: (context, grow, _) => Stack(
          children: [
            _DaySlots([
              for (final (i, (:day, :traffic)) in week.indexed)
                WeeklyUsageDay(
                  up: most == 0 ? 0 : traffic.up / most * grow,
                  down: most == 0 ? 0 : traffic.down / most * grow,
                  day: chartDate(context, day, 'd', '${day.day}'),
                  month: chartDate(
                    context,
                    day,
                    'MMM',
                    '${day.month}',
                  ).toUpperCase(),
                  selected: i == _selected,
                  label: _spoken(l10n, day, traffic),
                  onTap: () => setState(() => _selected = i),
                ),
            ]),
            if (most > 0) _pill(l10n, most, grow),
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

  /// Over the top of the selected day's bars, from a little left of them, or
  /// as far right as the chart goes.
  Widget _pill(AppLocalizations l10n, int most, double grow) {
    final traffic = widget.week[_selected].traffic;
    final tall = UsageBars.heightOf(math.max(traffic.up, traffic.down) / most);
    return Positioned(
      left: 0,
      right: 0,
      top: math.max(0, UsageBars.height - tall - 9.h),
      child: IgnorePointer(
        child: Opacity(
          // It shows once the bars have nearly grown.
          opacity: ((grow - 0.6) / 0.4).clamp(0.0, 1.0),
          child: CustomSingleChildLayout(
            delegate: _PillPlace(_selected / (widget.week.length - 1)),
            child: ChartTooltip(
              icon: Icons.arrow_upward_rounded,
              iconColor: InsightsStyle.download,
              text: DataUseCard.amount(l10n, traffic.total),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gives all [days] the same width, however wide their dates are, with the
/// first and the last day's bars at the very edges.
class _DaySlots extends StatelessWidget {
  const _DaySlots(this.days);

  final List<Widget> days;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final slot = (width - UsageBars.width) / (days.length - 1);
      return OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        maxWidth: slot * days.length,
        child: Row(children: [for (final day in days) Expanded(child: day)]),
      );
    },
  );
}

/// Places the pill by the bars at [along] the chart, 0 for the first day's
/// and 1 for the last's.
class _PillPlace extends SingleChildLayoutDelegate {
  const _PillPlace(this.along);

  final double along;

  @override
  Size getSize(BoxConstraints constraints) =>
      Size(constraints.maxWidth, ChartTooltip.height);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(Size(constraints.maxWidth, ChartTooltip.height));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final bars = along * (size.width - UsageBars.width);
    final most = math.max(0.0, size.width - childSize.width);
    return Offset((bars - 7.5.w).clamp(0.0, most), 0);
  }

  @override
  bool shouldRelayout(_PillPlace oldDelegate) => along != oldDelegate.along;
}
