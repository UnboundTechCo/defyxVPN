import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/activity_bar.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Time connected on each of the last 14 days. Tapping a day shows its
/// time; today's shows at first.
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
    final l10n = AppLocalizations.of(context);
    final summary = widget.summary;
    final daily = summary.daily;
    final most = daily.fold<int>(
      0,
      (m, d) => d.inSeconds > m ? d.inSeconds : m,
    );
    final selected = _selected ?? daily.length - 1;
    final localeDirection = Directionality.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InsightsLabel(l10n.insightsActivity),
        SizedBox(height: 4.h),
        SizedBox(
          height: 150.h,
          // Oldest to newest, left to right, in every locale.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < daily.length; i++)
                      Expanded(
                        child: ActivityBar(
                          fraction: most == 0 ? 0 : daily[i].inSeconds / most,
                          day: summary.days[i].day,
                          time: daily[i],
                          selected: i == selected && !summary.isEmpty,
                          onTap: () => setState(() => _selected = i),
                        ),
                      ),
                  ],
                ),
                if (summary.isEmpty)
                  _EmptyNote(l10n.insightsNoActivity, localeDirection),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text, this.direction);

  final String text;
  final TextDirection direction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Text(
        text,
        textAlign: TextAlign.center,
        textDirection: direction,
        style: InsightsStyle.item(color: Colors.white70),
      ),
    ),
  );
}
