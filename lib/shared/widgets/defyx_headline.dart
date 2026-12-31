import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "DefyxVPN" in yellow, as every page's headline starts. It reads the
/// same way in every language.
class DefyxLogoText extends StatelessWidget {
  const DefyxLogoText({super.key});

  static const Color color = Color(0xFFFFC927);

  /// The name as one word, for screen readers.
  static String spoken(AppLocalizations l10n) =>
      '${l10n.headerTitleFirst}${l10n.headerTitleRest}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    TextStyle style(double size, FontWeight weight) => TextStyle(
      fontSize: size.sp,
      fontFamily: AppTheme.fontFamily,
      fontWeight: weight,
      color: color,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: l10n.headerTitleFirst,
              style: style(35, FontWeight.w700),
            ),
            TextSpan(
              text: l10n.headerTitleRest,
              style: style(32, FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}

/// A page's headline (Preferences, Speed Test, Insights): the logo and
/// [first] on one line, [second] under it, in the size every page uses.
/// [first] may be empty, as "is" is in Persian.
class DefyxHeadline extends StatelessWidget {
  const DefyxHeadline({
    super.key,
    required this.page,
    required this.first,
    required this.second,
    this.secondWeight = FontWeight.w400,
  });

  /// The page's name. The headline doesn't say it, so screen readers do.
  final String page;
  final String first;
  final String second;
  final FontWeight secondWeight;

  @override
  Widget build(BuildContext context) {
    TextStyle style(FontWeight weight) => TextStyle(
      fontSize: AppTheme.statusHeadlineFontSize.sp,
      fontFamily: AppTheme.fontFamily,
      fontWeight: weight,
      color: Colors.white,
    );
    final app = DefyxLogoText.spoken(AppLocalizations.of(context));
    return Semantics(
      container: true,
      header: true,
      label: '$page. $app $first $second',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const DefyxLogoText(),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  first,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: style(FontWeight.w400),
                ),
              ),
            ],
          ),
          Text(
            second,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: style(secondWeight).copyWith(height: 1.1),
          ),
        ],
      ),
    );
  }
}
