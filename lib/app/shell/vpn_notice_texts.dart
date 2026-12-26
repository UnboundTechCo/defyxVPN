import 'dart:io';

import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What Android's VPN notification says (NoticeText there), in the app's
/// language. Android shows it while the app is closed, so it is given all
/// of it beforehand, and again when the language changes.
class VpnNoticeTexts {
  VpnNoticeTexts._();

  static const _channel = MethodChannel('com.defyx.vpn_notice');

  static void attach(WidgetRef ref) {
    if (kIsWeb || !Platform.isAndroid) return;
    ref.listenManual(
      languageProvider.select((state) => state.language),
      (_, language) => _channel
          .invokeMethod('setTexts', of(lookupAppLocalizations(language.locale)))
          .catchError((Object e) => AppLog.error('setTexts failed: $e')),
      fireImmediately: true,
    );
  }

  /// The texts by the keys Android knows them by.
  @visibleForTesting
  static Map<String, String> of(AppLocalizations l10n) => {
    'connecting': '${l10n.connecting}…',
    // Android puts the method in.
    'connected': l10n.vpnNoticeConnected('{method}'),
    'failed': l10n.vpnNoticeFailed,
    'nothingConnected': l10n.vpnNoticeNothingConnected,
    'slow': l10n.slowConnectionOffer,
    'failing': l10n.failingConnectionOffer,
    'dead': l10n.deadConnectionOffer,
    'slowAlone': l10n.slowConnectionAgain,
    'failingAlone': l10n.failingConnectionAgain,
    'deadAlone': l10n.deadConnectionAgain,
    'nextConfig': l10n.slowConnectionNext,
    'connectAgain': l10n.connectAgain,
    'disconnect': l10n.disconnect,
    'alerts': l10n.vpnNoticeAlerts,
  };
}
