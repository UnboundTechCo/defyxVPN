import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A dark round button with a white ×, for closing a page or panel shown
/// over the app (the Premium page, the Defyx Assistant chat). Works with
/// touch, a keyboard and a TV remote.
class RoundCloseButton extends StatelessWidget {
  const RoundCloseButton({
    super.key,
    required this.onTap,
    this.autofocus = false,
  });

  final VoidCallback onTap;

  /// Takes focus as it shows, e.g. on TV where nothing else has it.
  final bool autofocus;

  /// Width and height, before scaling.
  static const double size = 40;

  static const _background = Color(0xFF1C2F2B);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).close,
      excludeSemantics: true,
      onTap: onTap,
      child: TvFocusable(
        onTap: onTap,
        autofocus: autofocus,
        shape: BoxShape.circle,
        child: Container(
          width: size.w,
          height: size.w,
          decoration: const BoxDecoration(
            color: _background,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.close_rounded, size: 22.w, color: Colors.white),
        ),
      ),
    );
  }
}
