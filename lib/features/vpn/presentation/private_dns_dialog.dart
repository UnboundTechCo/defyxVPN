import 'package:defyx_vpn/features/vpn/presentation/vpn_notice_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Tells the user that Android sends DNS to a Private DNS hostname, which
/// can keep sites from loading while connected. Returns true when the user
/// wants the network settings.
class PrivateDnsDialog {
  static Future<bool?> show(BuildContext context, String host) {
    final l10n = AppLocalizations.of(context);
    return VpnNoticeDialog.show(
      context,
      title: l10n.privateDnsTitle,
      // The isolates keep the hostname left to right in Persian text.
      message: l10n.privateDnsMessage('\u2066$host\u2069'),
      confirm: l10n.privateDnsOpenSettings,
      dismiss: l10n.privateDnsDismiss,
    );
  }
}
