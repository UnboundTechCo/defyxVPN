import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/glass_box.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// See-through glass with a lock, to lay over a card that is part of
/// Premium. A tap opens the Premium page.
class PremiumGlass extends StatelessWidget {
  const PremiumGlass({super.key, required this.name});

  /// What is locked, for screen readers.
  final String name;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context).insightsPremiumOnly;
    final radius = BorderRadius.circular(12.r);
    return TvFocusable(
      onTap: () => context.push(DefyxVPNRoutes.premium.route),
      borderRadius: radius,
      child: Semantics(
        label: '$name: $text',
        excludeSemantics: true,
        child: GlassBox(
          borderRadius: radius,
          blur: 2,
          // A card on a low screen, as a phone on its side, has less room.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                CustomPaint(
                  painter: const _Corners(),
                  child: Padding(
                    padding: EdgeInsets.all(8.w),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 24.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  text.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: InsightsStyle.item(
                    size: 12,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The four corners of a frame around the lock.
class _Corners extends CustomPainter {
  const _Corners();

  @override
  void paint(Canvas canvas, Size size) {
    final arm = size.width / 4;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = Colors.white60;
    final corner = Path()
      ..moveTo(0, arm)
      ..quadraticBezierTo(0, 0, arm, 0);
    for (final (x, y) in const [
      (1.0, 1.0),
      (-1.0, 1.0),
      (1.0, -1.0),
      (-1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(x < 0 ? size.width : 0, y < 0 ? size.height : 0)
        ..scale(x, y)
        ..drawPath(corner, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Corners oldDelegate) => false;
}
