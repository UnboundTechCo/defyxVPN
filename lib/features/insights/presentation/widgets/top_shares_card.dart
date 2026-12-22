import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/share_row.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A labelled card listing [shares] most first: a bar as long as each
/// one's time against the first, and its name. The bars grow in.
class TopSharesCard extends StatelessWidget {
  const TopSharesCard({
    super.key,
    required this.title,
    required this.info,
    required this.shares,
    required this.barColor,
  });

  final String title;

  /// What the card shows, opened from its title.
  final String info;
  final List<UsageShare> shares;
  final Color barColor;

  static const double _padding = 14;

  /// Tall enough for a full list, so the two cards side by side match.
  static double get minHeight =>
      2 * _padding + ShareRow.pitch * InsightsSummary.shareRows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final most = shares.isEmpty ? 0 : shares.first.time.inSeconds;
    final still = InsightsStyle.still(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InsightsLabel(
          title,
          onInfo: () =>
              InsightsExplainer.show(context, title: title, body: info),
        ),
        SizedBox(height: 8.h),
        Container(
          constraints: BoxConstraints(minHeight: minHeight.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: _padding.h),
          decoration: BoxDecoration(
            color: InsightsStyle.card,
            borderRadius: BorderRadius.circular(12.r),
          ),
          alignment: shares.isEmpty ? Alignment.center : null,
          child: shares.isEmpty
              ? Text('—', style: InsightsStyle.item(color: InsightsStyle.label))
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: still ? 1 : 0, end: 1),
                  duration: still ? Duration.zero : const Duration(seconds: 1),
                  curve: InsightsStyle.curve,
                  builder: (context, grow, _) => Column(
                    children: [
                      for (final share in shares)
                        ShareRow(
                          name: (share.name ?? l10n.insightsOther)
                              .toUpperCase(),
                          fraction: most == 0
                              ? 0
                              : share.time.inSeconds / most * grow,
                          time: InsightsStyle.duration(l10n, share.time),
                          color: barColor,
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
