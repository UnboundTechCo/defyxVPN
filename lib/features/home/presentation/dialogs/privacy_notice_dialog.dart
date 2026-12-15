import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_body.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_footer.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_parts.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_record.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Says what the app sends and where. Usage statistics and crash reports
/// are on by default and turned off in Settings › Diagnostics & Experiments.
/// In the EU, the EEA, the UK and Switzerland they start off, and the notice
/// asks with a checkbox, unticked (TelemetryConsent.asksConsent).
class PrivacyNoticeDialog extends StatefulWidget {
  final Future<bool> Function() onAccept;

  /// Whether to mention the VPN profile. Off when the notice is shown again
  /// to a user who set up the VPN with an earlier version of it.
  final bool mentionVpnProfile;

  const PrivacyNoticeDialog({
    super.key,
    required this.onAccept,
    this.mentionVpnProfile = true,
  });

  @override
  State<PrivacyNoticeDialog> createState() => _PrivacyNoticeDialogState();

  /// Raised when the notice says something new; see
  /// [PrivacyNoticeRecord.version].
  static const version = PrivacyNoticeRecord.version;

  /// Whether this install accepted the current notice.
  static Future<bool> hasAcceptedCurrent() =>
      PrivacyNoticeRecord.hasAcceptedCurrent();

  static Future<void> show(
    BuildContext context,
    Future<bool> Function() onAccept, {
    bool mentionVpnProfile = true,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: PrivacyNoticeDialog(
            onAccept: onAccept,
            mentionVpnProfile: mentionVpnProfile,
          ),
        );
      },
    );
  }
}

class _PrivacyNoticeDialogState extends State<PrivacyNoticeDialog> {
  bool _isLoading = false;
  final _asksConsent = TelemetryConsent.asksConsent;
  late bool _shareDiagnostics = TelemetryConsent.isGranted;
  final _scroll = ScrollController();

  // Dividers show only while text is hidden past that edge.
  bool _hiddenAbove = false;
  bool _hiddenBelow = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _onScrollMetrics(ScrollMetrics metrics) {
    final hiddenAbove = metrics.pixels > metrics.minScrollExtent + 0.5;
    final hiddenBelow = metrics.pixels < metrics.maxScrollExtent - 0.5;
    if (hiddenAbove != _hiddenAbove || hiddenBelow != _hiddenBelow) {
      setState(() {
        _hiddenAbove = hiddenAbove;
        _hiddenBelow = hiddenBelow;
      });
    }
    return false; // let the Scrollbar see it too
  }

  bool get _isMobile => Platform.isAndroid || Platform.isIOS;

  Future<void> _handleGotIt() async {
    try {
      if (_isLoading) return;
      setState(() => _isLoading = true);

      if (_asksConsent) await TelemetryConsent.set(_shareDiagnostics);
      final accepted = await widget.onAccept();
      if (accepted) await PrivacyNoticeRecord.markAccepted();
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (accepted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      AppLog.error('Error in _handleGotIt: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.of(context).pop();
    }
  }

  List<String> _items(AppLocalizations l10n) => [
    l10n.privacyNoticeConnection,
    l10n.privacyNoticeUsageCount,
    if (TelemetryConsent.isSupported)
      _asksConsent
          ? l10n.privacyNoticeTelemetryOptIn
          : l10n.privacyNoticeTelemetry,
    if (_isMobile) l10n.privacyNoticeAds,
    l10n.privacyNoticeSpeedTest,
    l10n.privacyNoticeOwnTraffic,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screen = MediaQuery.sizeOf(context);
    final bodySize = PrivacyNoticeStyle.bodySize(screen.width);
    final body = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: bodySize,
      height: 1.5,
      color: PrivacyNoticeStyle.bodyColor,
    );
    final hint = body.copyWith(
      fontSize: bodySize * 0.87,
      color: PrivacyNoticeStyle.hintColor,
    );

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: PrivacyNoticeStyle.maxWidth,
          maxHeight: PrivacyNoticeStyle.maxDialogHeight(screen.height),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrivacyNoticeHeader(bodySize: bodySize),
            PrivacyNoticeEdgeDivider(visible: _hiddenAbove),
            Flexible(
              child: PrivacyNoticeBody(
                controller: _scroll,
                items: _items(l10n),
                style: body,
                onScrollMetrics: _onScrollMetrics,
              ),
            ),
            PrivacyNoticeEdgeDivider(visible: _hiddenBelow),
            PrivacyNoticeFooter(
              bodySize: bodySize,
              hint: hint,
              asksConsent: _asksConsent,
              shareDiagnostics: _shareDiagnostics,
              onShareDiagnosticsChanged: (value) =>
                  setState(() => _shareDiagnostics = value),
              showVpnProfile: _isMobile && widget.mentionVpnProfile,
              isLoading: _isLoading,
              onGotIt: _handleGotIt,
            ),
          ],
        ),
      ),
    );
  }
}
