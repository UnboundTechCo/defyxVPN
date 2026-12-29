import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/features/premium/domain/usage_volume.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_account_parts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

/// A plan's remaining data and days as two bars, full when nothing is used;
/// shimmering while they load, and a line with Retry when they can't be.
class PlanUsageBars extends StatelessWidget {
  const PlanUsageBars({super.key, required this.usage, required this.onRetry});

  static const Color dataColor = Color(0xFF10B981);
  static const Color timeColor = Color(0xFFFFC927);

  final AsyncValue<SubscriptionUsageResponse> usage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return usage.when(
      skipLoadingOnRefresh: false,
      data: (usage) => _bars(l10n, usage),
      loading: () => _bars(l10n, null),
      error: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.marketplaceInfoUsageError, style: _style),
          SizedBox(height: 8.h),
          AccountLink(
            label: l10n.marketplaceInfoRetry,
            color: const Color(0xFF1F4D3F),
            onTap: onRetry,
          ),
        ],
      ),
    );
  }

  Widget _bars(AppLocalizations l10n, SubscriptionUsageResponse? usage) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _UsageBar(
            label: l10n.marketplaceInfoRemainingData,
            value: usage == null ? null : _volume(l10n, usage),
            left: usage == null ? 0 : 1 - usage.usedVolumeFraction,
            color: dataColor,
          ),
          SizedBox(height: 14.h),
          _UsageBar(
            label: l10n.marketplaceInfoRemainingTime,
            value: usage == null
                ? null
                : '${usage.remainingDays} / ${usage.totalDays} '
                      '${l10n.marketplaceInfoDays}',
            left: usage == null ? 0 : 1 - usage.usedDaysFraction,
            color: timeColor,
          ),
        ],
      );

  /// "99 / 300 GB".
  static String _volume(
    AppLocalizations l10n,
    SubscriptionUsageResponse usage,
  ) {
    final megabytes = usesMegabytes(usage);
    String volume(double gb) => formatVolume(megabytes ? gb * 1024 : gb);
    final unit = megabytes
        ? l10n.marketplaceInfoMegabytes
        : l10n.marketplaceInfoGigabytes;
    return '${volume(usage.remainingVolumeGb)} / '
        '${volume(usage.totalVolumeGb)} $unit';
  }

  static TextStyle get _style => TextStyle(
    fontSize: 14.sp,
    fontFamily: AppTheme.fontFamily,
    color: const Color(0xFF575757),
    height: 1.3,
  );
}

/// [label] and [value] over a bar filled to [left] (0 to 1); without a value
/// yet, the bar shimmers.
class _UsageBar extends StatelessWidget {
  const _UsageBar({
    required this.label,
    required this.value,
    required this.left,
    required this.color,
  });

  final String label;
  final String? value;
  final double left;
  final Color color;

  static const _empty = Color(0xFFE4E4E4);

  @override
  Widget build(BuildContext context) {
    final bar = LinearProgressIndicator(
      value: left,
      minHeight: 8.h,
      color: color,
      backgroundColor: _empty,
      borderRadius: BorderRadius.circular(4.r),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Two lines where one is too short, as with large text.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8.w,
          children: [
            Text(label, style: PlanUsageBars._style),
            Text(
              value ?? '',
              style: PlanUsageBars._style.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        if (value == null)
          Shimmer.fromColors(
            baseColor: _empty,
            highlightColor: const Color(0xFFF8F8F8),
            enabled: AnimationService().shouldAnimate(),
            child: bar,
          )
        else
          bar,
      ],
    );
  }
}
