import 'dart:io';

import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/application/config_feedback_setting.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_assistant_rows.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_language_row.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DiagnosticsExperimentsDialog extends ConsumerStatefulWidget {
  const DiagnosticsExperimentsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const DiagnosticsExperimentsDialog(),
    );
  }

  @override
  ConsumerState<DiagnosticsExperimentsDialog> createState() =>
      _DiagnosticsExperimentsDialogState();
}

class _DiagnosticsExperimentsDialogState
    extends ConsumerState<DiagnosticsExperimentsDialog> {
  // TelemetryConsent doesn't notify listeners, so the switch keeps its own copy.
  bool _shareDiagnostics = TelemetryConsent.isGranted;

  bool get _isMobilePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hapticsEnabled = ref.watch(hapticsProvider);
    ref.watch(settingsProvider);
    final configFeedbackEnabled = ref.watch(configFeedbackSettingProvider);
    final autoReconnectEnabled = ref
        .read(settingsProvider.notifier)
        .isHealthCheckEnabled();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        padding: EdgeInsets.all(20.w),
        width: 343.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsDiagnosticsExperiments,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 20.sp,
                color: Colors.black,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 16.h),
            // Scrolls when the rows outgrow the screen (small phones, TV).
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const DiagnosticsLanguageRow(),
                    if (_isMobilePlatform) ...[
                      SizedBox(height: 12.h),
                      DiagnosticsSwitchRow(
                        label: l10n.settingsHapticFeedback,
                        value: hapticsEnabled,
                        onChanged: (value) => ref
                            .read(hapticsProvider.notifier)
                            .setEnabled(value),
                      ),
                    ],
                    SizedBox(height: 12.h),
                    DiagnosticsSwitchRow(
                      label: l10n.settingsAutoReconnect,
                      value: autoReconnectEnabled,
                      onChanged: (_) => ref
                          .read(settingsProvider.notifier)
                          .toggleSetting(
                            SettingsGroupId.trafficControl,
                            SettingsItemId.healthCheck,
                          ),
                    ),
                    SizedBox(height: 12.h),
                    DiagnosticsSwitchRow(
                      label: l10n.settingsConfigFeedback,
                      value: configFeedbackEnabled,
                      onChanged: (value) => ref
                          .read(configFeedbackSettingProvider.notifier)
                          .setEnabled(value),
                    ),
                    if (TelemetryConsent.isSupported) ...[
                      SizedBox(height: 12.h),
                      DiagnosticsSwitchRow(
                        label: l10n.settingsShareDiagnostics,
                        value: _shareDiagnostics,
                        onChanged: (value) {
                          setState(() => _shareDiagnostics = value);
                          TelemetryConsent.set(value);
                        },
                      ),
                    ],
                    if (AppFeatures.assistant) ...[
                      SizedBox(height: 16.h),
                      const DiagnosticsAssistantRows(),
                    ],
                    SizedBox(height: 12.h),
                    const DiagnosticsAppLogsRow(),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.h),
            AppButton(
              label: l10n.gotIt,
              onPressed: () => Navigator.of(context).pop(),
              size: AppButtonSize.small,
              variant: AppButtonVariant.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
