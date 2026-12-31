import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under a log: Close, and a button that copies [text] for support and says
/// so with [copied].
class LogDialogButtons extends StatelessWidget {
  const LogDialogButtons({
    super.key,
    required this.text,
    required this.copied,
    this.canCopy = true,
  });

  /// Asked for on the tap, so it is as new as the log then.
  final String Function() text;
  final String copied;
  final bool canCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            size: AppButtonSize.small,
            variant: AppButtonVariant.secondary,
            autofocus: TvSupport.isTv,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: AppButton(
            label: l10n.copyLogs,
            isDisabled: !canCopy,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text()));
              ToastUtil.showToast(copied);
            },
            size: AppButtonSize.small,
            variant: AppButtonVariant.primary,
          ),
        ),
      ],
    );
  }
}
