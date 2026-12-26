import 'package:defyx_vpn/features/vpn/presentation/vpn_notice_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Tells the user that this app is a copy signed by someone else, which
/// can't connect. Returns true when the user wants the original.
class UnofficialCopyDialog {
  static Future<bool?> show(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return VpnNoticeDialog.show(
      context,
      title: l10n.unofficialCopyTitle,
      message: l10n.unofficialCopyMessage,
      confirm: l10n.unofficialCopyGetOriginal,
      dismiss: l10n.unofficialCopyDismiss,
    );
  }
}
