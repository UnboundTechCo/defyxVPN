import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/data/plans_price.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_color.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_motion.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/plan_quote_text.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One plan in the list: a round tick, its name and its price (the range
/// of its device counts for a plan sold per device). Choosing it fills the
/// tick and colours the name and price.
class PremiumPlanRow extends ConsumerWidget {
  const PremiumPlanRow({super.key, required this.plan, required this.selected});

  final PlansResponse plan;
  final bool selected;

  static const _blue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final inIran = ref.watch(pricesInIranProvider).valueOrNull ?? true;
    final quote = PlanQuote.of(plan, inIran: inIran);
    final duration = PremiumMotion.of(context, PremiumMotion.select);
    TextStyle style(Color color) =>
        TextStyle(color: color, fontSize: 14.sp, fontWeight: FontWeight.w600);
    return TvFocusable(
      onTap: () => ref.read(selectedPlanProvider.notifier).state = plan,
      behavior: HitTestBehavior.deferToChild,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: const BoxDecoration(color: Colors.transparent),
        child: Row(
          children: [
            AnimatedContainer(
              duration: duration,
              curve: PremiumMotion.curve,
              width: 32.w,
              height: 32.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? _blue : Colors.grey,
                  width: 2,
                ),
                color: selected ? _blue : Colors.transparent,
              ),
              child: AnimatedScale(
                scale: selected ? 1 : 0,
                duration: duration,
                curve: selected ? Curves.easeOutBack : PremiumMotion.curve,
                child: Icon(Icons.check, color: Colors.white, size: 20.w),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: PremiumColor(
                color: selected ? const Color(0xFF1849D6) : Colors.black,
                builder: (_, color) => Text(plan.name, style: style(color)),
              ),
            ),
            PremiumColor(
              color: selected ? const Color(0xFF21AD86) : Colors.grey,
              builder: (_, color) =>
                  Text(quote.text(l10n), style: style(color)),
            ),
          ],
        ),
      ),
    );
  }
}
