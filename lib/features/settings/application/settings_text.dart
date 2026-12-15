import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// The settings' localized text, falling back to the English defaults.
/// It reads the translations when it is created, so it can be made before
/// an await and used after it.
class SettingsText {
  SettingsText([BuildContext? context])
    : _l10n = context != null ? AppLocalizations.of(context) : null;

  final AppLocalizations? _l10n;

  String get escapeModeTitle =>
      _l10n?.settingsEscapeMode ?? SettingsGroupTitle.trafficControl;
  String get splitTunnelTitle =>
      _l10n?.settingsSplitTunnel ?? SettingsItemTitle.splitTunnel;
  String get splitTunnelSubtitle =>
      _l10n?.settingsIncluded ?? SettingsSubtitle.splitTunnelIncluded;
  String get deepScanTitle =>
      _l10n?.settingsDeepScan ?? SettingsItemTitle.deepScan;
  String get healthCheckTitle =>
      _l10n?.settingsAutoReconnect ?? SettingsItemTitle.healthCheck;
  String get killSwitchTitle =>
      _l10n?.settingsKillSwitch ?? SettingsItemTitle.killSwitch;
  String get connectionMethodTitle =>
      _l10n?.settingsConnectionMethod ?? SettingsGroupTitle.connectionMethod;
  String get destinationTitle =>
      _l10n?.settingsDestination ?? SettingsItemTitle.destination;
  String get atLeastOneCoreRequired =>
      _l10n?.settingsAtLeastOneCoreRequired ??
      SettingsMessage.atLeastOneCoreRequired;
}
