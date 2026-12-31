import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// [language]'s name in the current language.
String languageLabel(AppLocalizations l10n, AppLanguage language) {
  switch (language) {
    case AppLanguage.english:
      return l10n.english;
    case AppLanguage.persian:
      return l10n.persian;
    case AppLanguage.chinese:
      return l10n.chinese;
    case AppLanguage.russian:
      return l10n.russian;
  }
}

/// One choice in the language menu; the selected one is bold.
class LanguageMenuOption extends StatelessWidget {
  const LanguageMenuOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.focusNode,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return TvFocusRing(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          focusNode: focusNode,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            color: selected ? const Color(0xFFF0F0F0) : Colors.transparent,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
