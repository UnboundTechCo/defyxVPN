import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/activity_bar.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show DateFormat;

/// Time protected on each of the last 7 days, with the week's total.
/// Tapping a day shows its date and time under the chart; today's at first.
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
    final empty = summary.protectedTotal == Duration.zero;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: InsightsLabel(l10n.insightsActivity)),
            if (!empty)
              Text(
                l10n.insightsProtectedWeek(
                  InsightsStyle.duration(l10n, summary.protectedTotal),
                ),
                style: InsightsStyle.item(),
              ),
          ],
        ),
        SizedBox(height: 4.h),
        SizedBox(
          height: 130.h,
          // Oldest to newest, left to right, in every locale.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                for (var i = 0; i < daily.length; i++)
                  Expanded(
                    child: ActivityBar(
                      fraction: most == 0 ? 0 : daily[i].inSeconds / most,
                      day: summary.days[i].day,
                      selected: i == selected && !empty,
                      onTap: () => setState(() => _selected = i),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (!empty) ...[
          SizedBox(height: 6.h),
          Center(
            child: Text(
              _dayText(context, l10n, selected),
              style: InsightsStyle.item(color: InsightsStyle.barSelected),
            ),
          ),
        ],
      ],
    );
  }

  String _dayText(BuildContext context, AppLocalizations l10n, int i) {
    final summary = widget.summary;
    final time = InsightsStyle.duration(l10n, summary.daily[i]);
    final locale = Localizations.localeOf(context).toLanguageTag();
    try {
      return '${DateFormat.MMMd(locale).format(summary.days[i])} · $time';
    } catch (_) {
      return time;
    }
  }
}
