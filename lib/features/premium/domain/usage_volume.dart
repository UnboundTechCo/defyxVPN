import 'package:defyx_vpn/core/utils/format_number.dart';
import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';

/// [volume] without a needless ".0": 5, 2.5, 1,140.
String formatVolume(double volume) => groupThousands(
  volume == volume.roundToDouble()
      ? volume.toInt().toString()
      : volume.toStringAsFixed(1),
);

/// Whether [usage]'s volumes read better in MB: a plan under 1 GB.
bool usesMegabytes(SubscriptionUsageResponse usage) =>
    usage.totalVolumeGb > 0 && usage.totalVolumeGb < 1;
