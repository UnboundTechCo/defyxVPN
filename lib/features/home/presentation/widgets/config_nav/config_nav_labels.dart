import 'dart:math' as math;

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The words over the track, on either side of the thumb at home: PRV before
/// it, only while there is somewhere to go back to, and NEXT CONFIG OR GROUP
/// after it, CONFIG over the thumb's stop for it and GROUP over the end
/// zone, however short the words are. On its way the thumb covers them;
/// at home it never does, so longer words shrink to their side. They keep
/// their places in every language; [textDirection], the locale's, is for
/// the words alone.
class ConfigNavLabels extends StatelessWidget {
  const ConfigNavLabels({
    super.key,
    required this.canGoBack,
    required this.thumbLeft,
    required this.thumbWidth,
    required this.afterConfig,
    required this.textDirection,
  });

  final bool canGoBack;

  /// Where the thumb is at home, and how wide.
  final double thumbLeft;
  final double thumbWidth;

  /// The track left after the thumb at the next config.
  final double afterConfig;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(
      color: Colors.white,
      fontFamily: AppTheme.fontFamily,
      fontSize: 9.5.sp,
      fontWeight: FontWeight.w400,
      height: 1,
    );
    final gap = SizedBox(width: 5.r);
    final clear = 4.r;
    Widget words(InlineSpan span) => Text.rich(
      span,
      textDirection: textDirection,
      maxLines: 1,
      softWrap: false,
      style: style,
    );

    return Row(
      children: [
        SizedBox(
          width: math.max(0, thumbLeft - clear),
          child: canGoBack
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: words(TextSpan(text: l10n.configNavPrevious)),
                )
              : null,
        ),
        SizedBox(width: thumbWidth + clear * 2),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  words(_nextConfig(l10n)),
                  ConstrainedBox(
                    constraints: BoxConstraints(minWidth: afterConfig + clear),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        gap,
                        words(
                          TextSpan(
                            text: l10n.configNavOr,
                            style: const TextStyle(
                              color: ConfigNavColors.quiet,
                            ),
                          ),
                        ),
                        gap,
                        words(TextSpan(text: l10n.configNavGroup)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// NEXT CONFIG with its action word picked out in green.
  static InlineSpan _nextConfig(AppLocalizations l10n) {
    final action = l10n.nextConfigAction;
    final label = l10n.nextConfig(action);
    final at = label.indexOf(action);
    if (at < 0) return TextSpan(text: label);
    return TextSpan(
      children: [
        TextSpan(text: label.substring(0, at)),
        TextSpan(
          text: action,
          style: const TextStyle(color: ConfigNavColors.action),
        ),
        TextSpan(text: label.substring(at + action.length)),
      ],
    );
  }
}
