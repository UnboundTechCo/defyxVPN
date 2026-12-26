import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_color.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_motion.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/plan_quote_text.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// How many devices a plan is bought for, as in the bot and the Mini App:
/// one tile per count, fewest first in the reading direction, each with the
/// data it comes with (more devices, more data). Idle without [onSelect].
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

  @override
  Widget build(BuildContext context) {
    final onSelect = this.onSelect;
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
        Row(
          children: [
            for (final (i, option) in options.indexed) ...[
              if (i > 0) SizedBox(width: 8.w),
              Expanded(
                child: _DeviceTile(
                  option: option,
                  selected: option.devices == selected,
                  onTap: onSelect == null ? null : () => onSelect(option),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// One device count: blue once chosen, like the chosen plan's tick.
class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final DeviceOption option;
  final bool selected;
  final VoidCallback? onTap;

  static const _blue = Color(0xFF2563EB);
  static const _idle = Color(0xFFEAEBEB);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final devices = option.devicesText(l10n);
    final volume = option.volumeText(l10n);
    final duration = PremiumMotion.of(context, PremiumMotion.select);
    final radius = BorderRadius.circular(12.r);
    TextStyle style(double size, FontWeight weight, Color color) =>
        TextStyle(fontSize: size, fontWeight: weight, color: color);
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: l10n.premiumDeviceOption(devices, volume),
      excludeSemantics: true,
      onTap: onTap,
      child: TvFocusable(
        onTap: onTap,
        enabled: onTap != null,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: duration,
          curve: PremiumMotion.curve,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: selected ? _blue : _idle,
            borderRadius: radius,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: PremiumColor(
                  color: selected ? Colors.white : Colors.black,
                  builder: (_, color) => Text(
                    devices,
                    maxLines: 1,
                    style: style(14.sp, FontWeight.w600, color),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: PremiumColor(
                  color: selected ? Colors.white : const Color(0xFF575757),
                  builder: (_, color) => Text(
                    volume,
                    maxLines: 1,
                    style: style(12.sp, FontWeight.w400, color),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
