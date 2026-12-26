import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/vpn/domain/original_app_source.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/app_dialog.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Tells the user that this app is a copy signed by someone else and how to
/// get the original: Android doesn't install it over a copy, and without the
/// copy there is no VPN to download it with, so the order matters.
///
/// It stays open after a link was opened: its steps go on from there.
class UnofficialCopyDialog extends StatelessWidget {
  const UnofficialCopyDialog({
    super.key,
    required this.blocked,
    required this.onOpen,
  });

  /// Whether this copy may not connect, instead of only being warned about.
  final bool blocked;

  final void Function(OriginalAppSource source) onOpen;

  static Future<void> show(
    BuildContext context, {
    required bool blocked,
    required void Function(OriginalAppSource source) onOpen,
  }) => showDialog<void>(
    context: context,
    builder: (_) => UnofficialCopyDialog(blocked: blocked, onOpen: onOpen),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gap = SizedBox(height: 12.h);
    // TVs rarely have a browser that can download the file.
    final offersGithub = !TvSupport.isTv;

    return AppDialog(
      maxWidth: 420, // As the privacy notice.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.unofficialCopyTitle,
            style: _text.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          gap,
          Text(
            blocked ? l10n.unofficialCopyBlocked : l10n.unofficialCopyMessage,
            style: _text,
          ),
          gap,
          if (offersGithub) ...[
            _steps(
              l10n.unofficialCopyFromGithub,
              l10n.unofficialCopyGithubSteps,
            ),
            gap,
          ],
          _steps(l10n.unofficialCopyFromPlay, l10n.unofficialCopyPlaySteps),
          SizedBox(height: 24.h),
          if (offersGithub) ...[
            AppButton(
              label: l10n.unofficialCopyDownload,
              onPressed: () => onOpen(OriginalAppSource.github),
              round: AppButtonRound.medium,
            ),
            SizedBox(height: 8.h),
          ],
          AppButton(
            label: l10n.unofficialCopyOpenPlay,
            onPressed: () => onOpen(OriginalAppSource.googlePlay),
            variant: offersGithub
                ? AppButtonVariant.outline
                : AppButtonVariant.primary,
            round: AppButtonRound.medium,
            autofocus: TvSupport.isTv,
          ),
          SizedBox(height: 8.h),
          AppButton(
            label: blocked
                ? l10n.unofficialCopyDismiss
                : l10n.unofficialCopyLater,
            onPressed: () => Navigator.of(context).pop(),
            variant: AppButtonVariant.secondary,
            round: AppButtonRound.medium,
          ),
        ],
      ),
    );
  }

  TextStyle get _text => TextStyle(
    fontSize: 14.sp,
    fontFamily: AppTheme.fontFamily,
    color: Colors.black54,
    height: 1.5,
  );

  /// One way to get the original: where from, then what to do in what order.
  Widget _steps(String from, String steps) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: from,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        TextSpan(text: ' $steps'),
      ],
    ),
    style: _text,
  );
}
