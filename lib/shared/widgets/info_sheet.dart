import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The app's white sheet that explains something (the design of the
/// subscription usage sheet): rising from the bottom over a dark barrier,
/// a bold title, grey text and a "Got it" button. Every such sheet uses it,
/// so there is one look.
abstract final class InfoSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool enableDrag = true,
  }) => showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    enableDrag: enableDrag,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.75),
    builder: builder,
  );
}

/// The sheet itself: white, rounded at the top, its [children] stacked and
/// scrolling when they don't fit.
class InfoSheetFrame extends StatelessWidget {
  const InfoSheetFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(38.w, 29.h, 38.w, 38.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// The sheet's title, after an optional [leading] icon.
class InfoSheetTitle extends StatelessWidget {
  const InfoSheetTitle(this.text, {super.key, this.leading});

  final String text;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final title = Semantics(
      header: true,
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 18.sp,
          fontFamily: AppTheme.fontFamily,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
      ),
    );
    if (leading == null) return title;
    return Row(
      children: [
        leading!,
        SizedBox(width: 13.w),
        Expanded(child: title),
      ],
    );
  }
}

/// The sheet's grey explaining text; [emphasis] sets it in the dark
/// colour of a fact about now.
class InfoSheetText extends StatelessWidget {
  const InfoSheetText(this.text, {super.key, this.emphasis = false});

  final String text;
  final bool emphasis;

  static const Color _grey = Color(0xFF8A8A8A);
  static const Color _dark = Color(0xFF2B2B2B);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 16.5.sp,
      fontFamily: AppTheme.fontFamily,
      fontWeight: emphasis ? FontWeight.w600 : FontWeight.w400,
      color: emphasis ? _dark : _grey,
      height: 1.3,
    ),
  );
}

/// "Got it": closes the sheet. Focused first on TV, so OK closes it.
class InfoSheetDoneButton extends StatelessWidget {
  const InfoSheetDoneButton({super.key, this.autofocus = false});

  final bool autofocus;

  @override
  Widget build(BuildContext context) => AppButton(
    label: AppLocalizations.of(context).gotIt,
    variant: AppButtonVariant.secondary,
    autofocus: autofocus,
    onPressed: () => Navigator.of(context).maybePop(),
  );
}
