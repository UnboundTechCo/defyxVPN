import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/utils/format_number.dart';
import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/subscription_usage_ring.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// [volume] without a needless ".0": 5, 2.5, 1,140.
String formatVolume(double volume) => groupThousands(
  volume == volume.roundToDouble()
      ? volume.toInt().toString()
      : volume.toStringAsFixed(1),
);

/// Whether [usage]'s volumes read better in MB: a plan under 1 GB.
bool usesMegabytes(SubscriptionUsageResponse usage) =>
    usage.totalVolumeGb > 0 && usage.totalVolumeGb < 1;

/// A subscription's remaining data and days as two rings; shimmering while
/// they load, and empty with a retry panel when they can't be fetched.
class MarketplaceUsageView extends StatelessWidget {
  const MarketplaceUsageView({
    super.key,
    required this.usage,
    required this.onRetry,
  });

  static const Color dataColor = Color(0xFF10B981);
  static const Color timeColor = Color(0xFFFFC927);
  static const String emptyValue = '--';

  final AsyncValue<SubscriptionUsageResponse> usage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return usage.when(
      skipLoadingOnRefresh: false,
      data: (usage) => _usage(l10n, usage),
      loading: () => _rings(
        const SubscriptionUsageRingShimmer(),
        const SubscriptionUsageRingShimmer(),
      ),
      error: (_, _) => _error(l10n),
    );
  }

  Widget _rings(Widget dataRing, Widget timeRing) {
    return Row(
      children: [
        Expanded(child: AspectRatio(aspectRatio: 1, child: dataRing)),
        SizedBox(width: 27.w),
        Expanded(child: AspectRatio(aspectRatio: 1, child: timeRing)),
      ],
    );
  }

  Widget _usage(AppLocalizations l10n, SubscriptionUsageResponse usage) {
    final megabytes = usesMegabytes(usage);
    String volume(double gb) => formatVolume(megabytes ? gb * 1024 : gb);
    return _rings(
      SubscriptionUsageRing(
        usedFraction: usage.usedVolumeFraction,
        remaining: volume(usage.remainingVolumeGb),
        total: volume(usage.totalVolumeGb),
        unit: megabytes
            ? l10n.marketplaceInfoMegabytes
            : l10n.marketplaceInfoGigabytes,
        label: l10n.marketplaceInfoRemainingData,
        color: dataColor,
      ),
      SubscriptionUsageRing(
        usedFraction: usage.usedDaysFraction,
        remaining: usage.remainingDays.toString(),
        total: usage.totalDays.toString(),
        unit: l10n.marketplaceInfoDays,
        label: l10n.marketplaceInfoRemainingTime,
        color: timeColor,
      ),
    );
  }

  Widget _error(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _rings(
          SubscriptionUsageRing(
            usedFraction: 0,
            remaining: emptyValue,
            total: '',
            unit: l10n.marketplaceInfoGigabytes,
            label: l10n.marketplaceInfoRemainingData,
            color: dataColor,
          ),
          SubscriptionUsageRing(
            usedFraction: 0,
            remaining: emptyValue,
            total: '',
            unit: l10n.marketplaceInfoDays,
            label: l10n.marketplaceInfoRemainingTime,
            color: timeColor,
          ),
        ),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsetsDirectional.fromSTEB(12.w, 4.h, 4.w, 4.h),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6E0),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 18.sp,
                color: const Color(0xFFD99A00),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  l10n.marketplaceInfoUsageError,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: AppTheme.fontFamily,
                    color: const Color(0xFF6B5200),
                    height: 1.3,
                  ),
                ),
              ),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1F4D3F),
                ),
                child: Text(
                  l10n.marketplaceInfoRetry.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: AppTheme.fontFamily,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
