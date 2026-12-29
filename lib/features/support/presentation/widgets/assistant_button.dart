import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/widgets/glass_box.dart';
import 'package:defyx_vpn/shared/widgets/liquid_glass.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The round liquid-glass button with the sparkle.
class AssistantButton extends StatelessWidget {
  const AssistantButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = NavBarMetrics.assistantButtonSize.w;
    return Semantics(
      label: AppLocalizations.of(context).assistantTitle,
      child: TvFocusable(
        key: const ValueKey('assistant-button'),
        onTap: onTap,
        shape: BoxShape.circle,
        child: LiquidGlassCircle(
          size: size,
          child: SvgPicture.asset(
            'assets/icons/sparkle.svg',
            width: 22.w,
            height: 22.w,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

/// "Do you need any help?" beside the button, its square corner on it; a
/// tap opens the chat.
class AssistantHint extends StatelessWidget {
  const AssistantHint({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('assistant-hint'),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 220.w),
          child: GlassBox(
            borderRadius: BorderRadius.circular(
              21.r,
            ).copyWith(bottomRight: Radius.zero),
            tint: 0.2,
            blur: 16,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.5.w),
              child: Text(
                AppLocalizations.of(context).assistantHint,
                style: TextStyle(color: Colors.white, fontSize: 13.sp),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How the button comes and goes: it pops.
Widget assistantPop(Widget child, Animation<double> animation) =>
    ScaleTransition(
      scale: animation,
      child: FadeTransition(opacity: animation, child: child),
    );

/// How the chat card comes and goes: it grows from the button's corner.
Widget assistantGrow(Widget child, Animation<double> animation) =>
    FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        alignment: Alignment.bottomRight,
        scale: Tween(begin: 0.9, end: 1.0).animate(animation),
        child: child,
      ),
    );
