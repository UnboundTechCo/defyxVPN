import 'dart:io';

import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/settings/application/settings_ui_port.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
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
  final MenuController _languageMenuController = MenuController();
  final FocusNode _languageTriggerFocusNode = FocusNode(
    debugLabel: 'LanguageMenuTrigger',
  );
  final FocusNode _firstLanguageOptionFocusNode = FocusNode(
    debugLabel: 'FirstLanguageOption',
  );

  // TelemetryConsent doesn't notify listeners, so the switch keeps its own copy.
  bool _shareDiagnostics = TelemetryConsent.isGranted;

  bool get _isMobilePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  bool get _usingDpad =>
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void dispose() {
    _languageTriggerFocusNode.dispose();
    _firstLanguageOptionFocusNode.dispose();
    super.dispose();
  }

  void _toggleLanguageMenu() {
    if (_languageMenuController.isOpen) {
      _closeLanguageMenu();
      return;
    }
    _languageMenuController.open();
    // With a remote, move focus into the menu so a language can be chosen.
    if (_usingDpad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _languageMenuController.isOpen) {
          _firstLanguageOptionFocusNode.requestFocus();
        }
      });
    }
  }

  void _closeLanguageMenu() {
    _languageMenuController.close();
    if (_usingDpad && mounted) _languageTriggerFocusNode.requestFocus();
  }

  /// Back closes the language menu instead of the dialog.
  Future<bool> _handleBackButton() async {
    if (!_languageMenuController.isOpen) return false;
    _closeLanguageMenu();
    return true;
  }

  String _languageLabel(AppLocalizations l10n, AppLanguage language) {
    switch (language) {
      case AppLanguage.english:
        return l10n.english;
      case AppLanguage.persian:
        return l10n.persian;
      case AppLanguage.chinese:
        return l10n.chinese;
      case AppLanguage.russian:
        return l10n.russian;
    }
  }

  TextStyle get _labelStyle => TextStyle(
        fontSize: 14.sp,
        fontFamily: AppTheme.fontFamily,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
        letterSpacing: 0.3,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageState = ref.watch(languageProvider);
    final languageNotifier = ref.read(languageProvider.notifier);
    final hapticsEnabled = ref.watch(hapticsProvider);
    ref.watch(settingsProvider);
    final autoReconnectEnabled =
        ref.read(settingsProvider.notifier).isHealthCheckEnabled();

    final dialog = Dialog(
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
            _buildLanguageRow(l10n, languageState, languageNotifier),
            if (_isMobilePlatform) ...[
              SizedBox(height: 12.h),
              _buildSwitchRow(
                label: l10n.settingsHapticFeedback,
                value: hapticsEnabled,
                onChanged: (value) =>
                    ref.read(hapticsProvider.notifier).setEnabled(value),
              ),
            ],
            SizedBox(height: 12.h),
            _buildSwitchRow(
              label: l10n.settingsAutoReconnect,
              value: autoReconnectEnabled,
              onChanged: (_) =>
                  ref.read(settingsProvider.notifier).toggleSetting(
                        SettingsGroupId.trafficControl,
                        SettingsItemId.healthCheck,
                      ),
            ),
            if (TelemetryConsent.isSupported) ...[
              SizedBox(height: 12.h),
              _buildSwitchRow(
                label: l10n.settingsShareDiagnostics,
                value: _shareDiagnostics,
                onChanged: (value) {
                  setState(() => _shareDiagnostics = value);
                  TelemetryConsent.set(value);
                },
              ),
            ],
            SizedBox(height: 12.h),
            _buildAppLogsRow(l10n),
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

    if (Router.maybeOf(context) == null) return dialog;
    return BackButtonListener(
      onBackButtonPressed: _handleBackButton,
      child: dialog,
    );
  }

  Widget _buildLanguageRow(
    AppLocalizations l10n,
    LanguageState languageState,
    LanguageNotifier languageNotifier,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _toggleLanguageMenu,
            behavior: HitTestBehavior.opaque,
            child: Text(
              l10n.language.toUpperCase(),
              style: _labelStyle,
            ),
          ),
          MenuAnchor(
            controller: _languageMenuController,
            childFocusNode: _languageTriggerFocusNode,
            alignmentOffset: Offset(0, 4.h),
            consumeOutsideTap: true,
            useRootOverlay: true,
            style: MenuStyle(
              alignment: AlignmentDirectional.bottomEnd,
              backgroundColor: WidgetStateProperty.all(Colors.white),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              elevation: WidgetStateProperty.all(8),
              padding: WidgetStateProperty.all(EdgeInsets.zero),
            ),
            menuChildren: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 220.h),
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: 180.w,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _languageOption(
                          label: l10n.settingsAutoDetect,
                          selected: languageState.isAutoDetect,
                          focusNode: _firstLanguageOptionFocusNode,
                          onTap: () {
                            languageNotifier.enableAutoDetect();
                            _closeLanguageMenu();
                          },
                        ),
                        ...AppLanguage.values.map(
                          (language) => _languageOption(
                            label: _languageLabel(l10n, language),
                            selected: !languageState.isAutoDetect &&
                                languageState.language == language,
                            onTap: () {
                              languageNotifier.changeLanguage(language);
                              _closeLanguageMenu();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            builder: (context, controller, child) {
              // First control in the dialog, so it gets focus on TV.
              return TvFocusable(
                focusNode: _languageTriggerFocusNode,
                autofocus: TvSupport.isTv,
                onTap: _toggleLanguageMenu,
                borderRadius: BorderRadius.circular(6.r),
                ringOutset: 4,
                child: child!,
              );
            },
            child: Text(
              languageState.isAutoDetect
                  ? l10n.settingsAutoDetect
                  : _languageLabel(l10n, languageState.language),
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppTheme.fontFamily,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageOption({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    FocusNode? focusNode,
  }) {
    return TvFocusRing(
      child: InkWell(
        onTap: onTap,
        focusNode: focusNode,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          color: selected ? const Color(0xFFF0F0F0) : Colors.transparent,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15.sp,
              fontFamily: AppTheme.fontFamily,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              color: Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label.toUpperCase(), style: _labelStyle)),
          SizedBox(width: 12.w),
          DefyxSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildAppLogsRow(AppLocalizations l10n) {
    return TvFocusRing(
      borderRadius: BorderRadius.circular(6.r),
      ringOutset: 4,
      child: InkWell(
        onTap: () => ref.read(settingsUiPortProvider).showAppLogs(context),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.appLogs.toUpperCase(), style: _labelStyle),
              Icon(Icons.chevron_right, size: 20.sp, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
