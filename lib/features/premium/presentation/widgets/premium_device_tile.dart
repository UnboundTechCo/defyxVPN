import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_motion.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/plan_quote_text.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One device count and its data, on white: only the border tells the chosen
/// one, blue instead of grey.
class PremiumDeviceTile extends StatelessWidget {
  const PremiumDeviceTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final DeviceOption option;
  final bool selected;
  final VoidCallback? onTap;

  static const activeBorder = Color(0xFF1849D6);
  static const idleBorder = Color(0xFFD8D8D8);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final devices = option.devicesText(l10n);
    final volume = option.volumeText(l10n);
    final radius = BorderRadius.circular(12.r);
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
          duration: PremiumMotion.of(context, PremiumMotion.select),
          curve: PremiumMotion.curve,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: selected ? activeBorder : idleBorder,
              width: 1.5,
            ),
            borderRadius: radius,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _line(devices, 14.sp, FontWeight.w600, Colors.black),
              SizedBox(height: 4.h),
              _line(volume, 12.sp, FontWeight.w400, const Color(0xFF575757)),
            ],
          ),
        ),
      ),
    );
  }

  /// [text] on one line, smaller when the tile is too narrow for it.
  static Widget _line(
    String text,
    double size,
    FontWeight weight,
    Color color,
  ) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      style: TextStyle(fontSize: size, fontWeight: weight, color: color),
    ),
  );
}
