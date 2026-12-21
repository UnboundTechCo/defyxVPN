import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The words over the track, each over the part it names: PRV at the start,
/// greyed out while there is nowhere to go back to, and NEXT CONFIG OR
/// GROUP toward the end, GROUP over the end zone. They keep their places in
/// every language; [textDirection], the locale's, is for the words alone.
class ConfigNavLabels extends StatelessWidget {
  const ConfigNavLabels({
    super.key,
    required this.canGoBack,
    required this.textDirection,
  });

  final bool canGoBack;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(
      color: Colors.white,
      fontFamily: AppTheme.fontFamily,
      fontSize: 11.sp,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.3,
      height: 1,
    );
    final gap = SizedBox(width: 6.r);
    Widget words(InlineSpan span) => Text.rich(
      span,
      textDirection: textDirection,
      maxLines: 1,
      softWrap: false,
      style: style,
    );

    return Row(
      children: [
        words(
          TextSpan(
            text: l10n.configNavPrevious,
            style: canGoBack
                ? null
                : const TextStyle(color: ConfigNavColors.off),
          ),
        ),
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
                  gap,
                  words(
                    TextSpan(
                      text: l10n.configNavOr,
                      style: const TextStyle(color: ConfigNavColors.quiet),
                    ),
                  ),
                  gap,
                  words(TextSpan(text: l10n.configNavGroup)),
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
