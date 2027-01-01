import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/assistant_rows.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/panel_switch_row.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/settings_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Settings › Privacy: what leaves the device. A switch for each purpose:
/// the statistics and crash reports, and what the Defyx Assistant may use.
class PrivacyPanel extends StatefulWidget {
  const PrivacyPanel({super.key});

  /// Whether there is anything to choose on this device.
  static bool get hasRows =>
      TelemetryConsent.isSupported || AppFeatures.assistant;

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => const PrivacyPanel(),
  );

  @override
  State<PrivacyPanel> createState() => _PrivacyPanelState();
}

class _PrivacyPanelState extends State<PrivacyPanel> {
  // TelemetryConsent doesn't notify listeners, so the switch keeps its own copy.
  bool _shareDiagnostics = TelemetryConsent.isGranted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sharing = TelemetryConsent.isSupported;
    return SettingsPanel(
      title: l10n.settingsPrivacy,
      rows: [
        if (sharing)
          PanelSwitchRow(
            label: l10n.settingsShareDiagnostics,
            note: l10n.settingsShareDiagnosticsNote,
            value: _shareDiagnostics,
            onChanged: (value) {
              setState(() => _shareDiagnostics = value);
              TelemetryConsent.set(value);
            },
            autofocus: TvSupport.isTv,
          ),
        if (sharing && AppFeatures.assistant) SizedBox(height: 16.h),
        if (AppFeatures.assistant)
          AssistantRows(autofocus: TvSupport.isTv && !sharing),
      ],
    );
  }
}
