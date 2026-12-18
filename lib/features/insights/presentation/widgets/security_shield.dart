import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A hexagonal shield with a lock: green and locked while the connection is
/// secure, amber and open while it isn't.
class SecurityShield extends StatelessWidget {
  const SecurityShield({super.key, required this.secure});

  final bool secure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = secure ? InsightsStyle.secure : InsightsStyle.notSecure;
    return Semantics(
      label: secure ? l10n.insightsSecure : l10n.insightsNotSecure,
      child: SizedBox(
        width: 96.w,
        height: 110.w,
        child: ClipPath(
          clipper: _HexagonClipper(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.9),
                  color.withValues(alpha: 0),
                ],
              ),
            ),
            alignment: const Alignment(0, -0.25),
            child: Icon(
              secure ? Icons.lock_outline : Icons.lock_open_outlined,
              size: 30.w,
              color: secure ? const Color(0xFF8DFFB8) : const Color(0xFFFFE07A),
            ),
          ),
        ),
      ),
    );
  }
}

/// A hexagon standing on a point.
class _HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h * 0.25)
      ..lineTo(w, h * 0.75)
      ..lineTo(w / 2, h)
      ..lineTo(0, h * 0.75)
      ..lineTo(0, h * 0.25)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
