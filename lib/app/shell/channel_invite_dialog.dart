import 'package:defyx_vpn/core/config/telegram_channel.dart';
import 'package:defyx_vpn/features/vpn/presentation/vpn_notice_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/web_view/open_link.dart';
import 'package:flutter/material.dart';

/// Invites the user to our official Telegram channel, in their language, and
/// opens it when they want to join.
class ChannelInviteDialog {
  static Future<void> show(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final url = telegramChannelUrl(l10n.localeName);
    final join = await VpnNoticeDialog.show(
      context,
      title: l10n.channelInviteTitle,
      message: l10n.channelInviteMessage,
      confirm: l10n.channelInviteOpen,
      dismiss: l10n.channelInviteDismiss,
    );
    if (join == true) await openLink(url);
  }
}
