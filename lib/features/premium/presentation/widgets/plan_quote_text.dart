import 'package:defyx_vpn/core/utils/format_number.dart';
import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/data/plans_price.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

extension PlanQuoteText on PlanQuote {
  /// "9.00 Credits", or "1.80 – 9.00 Credits" for a range.
  String text(AppLocalizations l10n) => isRange
      ? l10n.creditsPriceRange(minText, maxText)
      : l10n.creditsPrice(minText);
}

extension DeviceOptionText on DeviceOption {
  /// "3 devices".
  String devicesText(AppLocalizations l10n) => l10n.premiumDeviceCount(devices);

  /// "12 GB", "12.5 GB", "1,140 GB", or "Unlimited" for 0.
  String volumeText(AppLocalizations l10n) => dataVolumeGb > 0
      ? l10n.premiumDataVolume(
          groupThousands(
            dataVolumeGb.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), ''),
          ),
        )
      : l10n.premiumUnlimitedData;
}
