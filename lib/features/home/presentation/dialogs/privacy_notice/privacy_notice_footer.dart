import 'dart:math' as math;

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';

/// Fixed below the scrolling text, so the choice and the button are always
/// in reach: the diagnostics checkbox (where consent is asked), the VPN
/// profile note and the "Got it" button.
class PrivacyNoticeFooter extends StatelessWidget {
  const PrivacyNoticeFooter({
    super.key,
    required this.bodySize,
    required this.hint,
    required this.asksConsent,
    required this.shareDiagnostics,
    required this.onShareDiagnosticsChanged,
    required this.showVpnProfile,
    required this.isLoading,
    required this.onGotIt,
  });

  final double bodySize;
  final TextStyle hint;
  final bool asksConsent;
  final bool shareDiagnostics;
  final ValueChanged<bool> onShareDiagnosticsChanged;
  final bool showVpnProfile;
  final bool isLoading;
  final VoidCallback onGotIt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(20, 14, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (asksConsent) ...[_buildConsent(l10n), SizedBox(height: 14)],
          // Right above the button it describes.
          if (showVpnProfile) ...[
            Text(
              l10n.privacyNoticeVpnProfile,
              textAlign: TextAlign.center,
              style: hint,
            ),
            SizedBox(height: 10),
          ],
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : onGotIt,
              style: ElevatedButton.styleFrom(
                backgroundColor: PrivacyNoticeStyle.accent,
                disabledBackgroundColor: PrivacyNoticeStyle.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      l10n.privacyNoticeGotIt,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: bodySize + 0.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // One focus stop for the remote: the whole panel toggles, the checkbox
  // itself does not take focus and a screen reader hears one checkbox. The
  // hint sits under the label it explains.
  Widget _buildConsent(AppLocalizations l10n) {
    final label = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: bodySize,
      height: 1.4,
      fontWeight: FontWeight.w500,
      color: PrivacyNoticeStyle.titleColor,
    );
    // Centre the label's first line on the 48px checkbox.
    final labelTop = math.max(0.0, (48 - bodySize * 1.4) / 2);
    return Material(
      color: PrivacyNoticeStyle.panelColor,
      borderRadius: BorderRadius.circular(12),
      child: Semantics(
        // Else it is read as one with the notice's title.
        container: true,
        checked: shareDiagnostics,
        child: TvFocusable(
          onTap: () => onShareDiagnosticsChanged(!shareDiagnostics),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(2, 0, 14, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: ExcludeFocus(
                    child: Checkbox(
                      value: shareDiagnostics,
                      activeColor: PrivacyNoticeStyle.accent,
                      side: const BorderSide(
                        color: Color(0xFF8A8A8A),
                        width: 1.5,
                      ),
                      onChanged: (value) =>
                          onShareDiagnosticsChanged(value ?? false),
                    ),
                  ),
                ),
                SizedBox(width: 2),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: labelTop),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.privacyNoticeShareDiagnostics, style: label),
                        SizedBox(height: 2),
                        Text(l10n.privacyNoticeChangeLater, style: hint),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
