import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The shield beside the checks: green with a ticked lock while the
/// connection is secure, amber with an open lock while it isn't. It fades
/// from one to the other.
class SecurityShield extends StatelessWidget {
  const SecurityShield({super.key, required this.secure});

  final bool secure;

  static const lockCheckIcon = 'assets/icons/insights_lock_check.svg';
  static const lockOpenIcon = 'assets/icons/insights_lock_open.svg';

  static const width = 102.0;
  static const height = 121.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: secure ? l10n.insightsSecure : l10n.insightsNotSecure,
      child: SizedBox(
        width: width.w,
        height: height.w,
        child: AnimatedSwitcher(
          duration: InsightsStyle.still(context)
              ? Duration.zero
              : InsightsStyle.motion,
          child: _ShieldFace(key: ValueKey(secure), secure: secure),
        ),
      ),
    );
  }
}

class _ShieldFace extends StatelessWidget {
  const _ShieldFace({super.key, required this.secure});

  final bool secure;

  static const _secure = [Color(0xFF3A7B42), Color(0xFF1E3729)];
  static const _notSecure = [Color(0xFF83632B), Color(0xFF433F32)];

  @override
  Widget build(BuildContext context) {
    final colors = secure ? _secure : _notSecure;
    return CustomPaint(
      painter: _ShieldPainter([...colors, colors.last.withValues(alpha: 0)]),
      child: Align(
        // A little above the middle, where the shield is widest.
        alignment: const Alignment(0, -0.14),
        child: SvgPicture.asset(
          secure ? SecurityShield.lockCheckIcon : SecurityShield.lockOpenIcon,
          width: 30.w,
          height: 30.w,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// A shield with a low peak on top, shoulders, slightly narrowing sides and
/// a point at the bottom, filled top to bottom with [colors] and outlined.
class _ShieldPainter extends CustomPainter {
  _ShieldPainter(this.colors);

  final List<Color> colors;

  static Path outline(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w, h * 0.175)
      ..lineTo(w * 0.93, h * 0.704)
      ..lineTo(w * 0.5, h)
      ..lineTo(w * 0.07, h * 0.704)
      ..lineTo(0, h * 0.175)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = outline(size);
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: const [0, 0.6, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white.withValues(alpha: 0.28),
    );
  }

  @override
  bool shouldRepaint(_ShieldPainter old) => !listEquals(old.colors, colors);
}
