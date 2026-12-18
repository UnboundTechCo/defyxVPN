import 'dart:math' as math;

import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/activity_bar.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/chart_tooltip.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show DateFormat;

/// Time protected on each day, oldest left. The bars grow in when it
/// opens; tapping a day selects it and moves the pill with its time there.
/// Today is selected at first.
class ActivityChart extends StatefulWidget {
  const ActivityChart({super.key, required this.summary});

  final InsightsSummary summary;

  @override
  State<ActivityChart> createState() => _ActivityChartState();
}

class _ActivityChartState extends State<ActivityChart> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final daily = widget.summary.daily;
    final most = daily.fold<int>(0, (m, d) => math.max(m, d.inSeconds));
    final selected = _selected ?? daily.length - 1;
    final still = InsightsStyle.still(context);
    final height = 150.h;
    final labels = 6.h + 2.2 * MediaQuery.textScalerOf(context).scale(9.sp) + 2;
    double fraction(int i) => most == 0 ? 0 : daily[i].inSeconds / most;
    // Oldest to newest, left to right, in every locale.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final bar = ActivityBar.barWidth.w;
            final pitch = (width - bar) / (daily.length - 1);
            double center(int i) => bar / 2 + i * pitch;
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : 0, end: 1),
              duration: still ? Duration.zero : const Duration(seconds: 1),
              curve: InsightsStyle.curve,
              builder: (context, grow, _) => SizedBox(
                height: height + labels,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < daily.length; i++)
                      Positioned(
                        left: center(i) - pitch / 2,
                        top: 0,
                        bottom: 0,
                        child: _bar(
                          i,
                          fraction(i) * grow,
                          height,
                          pitch,
                          i == selected && most > 0,
                          still,
                        ),
                      ),
                    if (most > 0)
                      _tooltip(
                        context,
                        text: InsightsStyle.clock(daily[selected]),
                        center: center(selected),
                        barTop:
                            height -
                            ActivityBar.heightOf(fraction(selected), height),
                        chart: Size(width, height),
                        // It shows once the bars have nearly grown.
                        opacity: ((grow - 0.6) / 0.4).clamp(0.0, 1.0),
                        still: still,
                      )
                    else
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: height,
                        child: Center(child: _noActivity(context)),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _bar(
    int i,
    double fraction,
    double height,
    double width,
    bool selected,
    bool still,
  ) {
    final l10n = AppLocalizations.of(context);
    final day = widget.summary.days[i];
    final locale = Localizations.localeOf(context).toLanguageTag();
    String format(String pattern, String fallback) {
      try {
        return DateFormat(pattern, locale).format(day);
      } catch (_) {
        return fallback;
      }
    }

    final time = InsightsStyle.duration(l10n, widget.summary.daily[i]);
    return ActivityBar(
      fraction: fraction,
      height: height,
      width: width,
      day: format('d', '${day.day}'),
      month: format('MMM', '${day.month}').toLowerCase(),
      selected: selected,
      label: '${format('MMMd', '${day.month}/${day.day}')}: $time',
      onTap: () => setState(() => _selected = i),
      still: still,
    );
  }

  /// The pill beside the selected bar's top, to its right, or to its left
  /// where the right would run off the chart.
  Widget _tooltip(
    BuildContext context, {
    required String text,
    required double center,
    required double barTop,
    required Size chart,
    required double opacity,
    required bool still,
  }) {
    final width = ChartTooltip.widthOf(context, text);
    final right = center - 3.w;
    final left = right + width > chart.width ? center + 3.w - width : right;
    final top = (barTop + 12.h).clamp(0.0, chart.height - ChartTooltip.height);
    return AnimatedPositioned(
      duration: still ? Duration.zero : const Duration(milliseconds: 250),
      curve: InsightsStyle.curve,
      left: left,
      top: top,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: ChartTooltip(text: text),
        ),
      ),
    );
  }

  Widget _noActivity(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 24.w),
    child: Text(
      AppLocalizations.of(context).insightsNoActivity,
      textAlign: TextAlign.center,
      textDirection: Directionality.of(this.context),
      style: InsightsStyle.item(color: Colors.white70),
    ),
  );
}
