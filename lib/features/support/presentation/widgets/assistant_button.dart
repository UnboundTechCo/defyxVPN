import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/widgets/glass_box.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The round see-through glass button with the sparkle.
class AssistantButton extends StatelessWidget {
  const AssistantButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = NavBarMetrics.assistantButtonSize.w;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).assistantTitle,
      child: TvFocusable(
        key: const ValueKey('assistant-button'),
        onTap: onTap,
        shape: BoxShape.circle,
        child: GlassBox(
          circle: true,
          tint: 0.05,
          blur: 14,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/sparkle.svg',
                width: 22.w,
                height: 22.w,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Do you need any help?" beside the button; a tap opens the chat.
class AssistantHint extends StatelessWidget {
  const AssistantHint({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('assistant-hint'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 220.w),
        child: GlassBox(
          borderRadius: BorderRadius.circular(18.r),
          tint: 0.06,
          shade: 0.3,
          blur: 16,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 10.h, 22.w, 10.h),
            child: Text(
              AppLocalizations.of(context).assistantHint,
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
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
