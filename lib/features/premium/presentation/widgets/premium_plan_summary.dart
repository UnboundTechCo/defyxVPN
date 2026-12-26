import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/data/plans_price.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_motion.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/plan_quote_text.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The top of a plan's page: "What You'll Get", its name and description.
class PremiumPlanIntro extends StatelessWidget {
  const PremiumPlanIntro({super.key, required this.plan});

  final PlansResponse plan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).whatYoullGet,
          style: TextStyle(
            color: const Color(0xFFA9A9AA),
            fontSize: 30.sp,
            fontWeight: FontWeight.w300,
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          plan.name,
          style: TextStyle(
            color: Colors.black,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          plan.description,
          style: TextStyle(color: const Color(0xFF575757), fontSize: 18.sp),
        ),
      ],
    );
  }
}

/// "9.00 Credits / 3 Months". A plan sold per device shows the range of its
/// counts until one is picked ([option]); the price then fades to its own.
/// A price too wide for the line shrinks to fit.
class PremiumPlanPrice extends ConsumerWidget {
  const PremiumPlanPrice({super.key, required this.plan, this.option});

  final PlansResponse plan;
  final DeviceOption? option;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final inIran = ref.watch(pricesInIranProvider).valueOrNull ?? true;
    final price = PlanQuote.of(plan, inIran: inIran, option: option).text(l10n);
    final rest = TextStyle(color: const Color(0xFF515151), fontSize: 20.sp);
    return Row(
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: AnimatedSwitcher(
              duration: PremiumMotion.of(context, PremiumMotion.select),
              layoutBuilder: (current, previous) => Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [...previous, ?current],
              ),
              child: Text(
                price,
                key: ValueKey(price),
                style: TextStyle(
                  color: const Color(0xFF4CAF7F),
                  fontSize: 34.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Text('/ ', style: rest),
        Text(
          '${(plan.durationDays / 30).round()}',
          style: rest.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(' ${l10n.months}', style: rest),
      ],
    );
  }
}
