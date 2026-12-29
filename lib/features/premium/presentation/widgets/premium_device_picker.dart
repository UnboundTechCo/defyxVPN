import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_device_tile.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How many devices a plan is bought for, as in the bot and the Mini App:
/// one tile per count, [perRow] in a row, fewest first in the reading
/// direction, each with the data it comes with (more devices, more data).
/// Idle without [onSelect].
class PremiumDevicePicker extends StatelessWidget {
  const PremiumDevicePicker({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<DeviceOption> options;

  /// The chosen count, or null before one is picked.
  final int? selected;
  final ValueChanged<DeviceOption>? onSelect;

  static const perRow = 3;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).premiumChooseDevices,
          style: TextStyle(
            color: Colors.black,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        for (var first = 0; first < options.length; first += perRow) ...[
          if (first > 0) SizedBox(height: 8.h),
          _row(first),
        ],
      ],
    );
  }

  /// The row that starts at option [first], its tiles all as tall as the
  /// tallest. A short row keeps its tiles as wide as the others, with the
  /// rest of it left empty.
  Widget _row(int first) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = first; i < first + perRow; i++) ...[
          if (i > first) SizedBox(width: 8.w),
          Expanded(
            child: i < options.length ? _tile(options[i]) : const SizedBox(),
          ),
        ],
      ],
    ),
  );

  Widget _tile(DeviceOption option) {
    final onSelect = this.onSelect;
    return PremiumDeviceTile(
      option: option,
      selected: option.devices == selected,
      onTap: onSelect == null ? null : () => onSelect(option),
    );
  }
}
