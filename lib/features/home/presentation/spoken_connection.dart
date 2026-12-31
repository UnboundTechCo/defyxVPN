import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

/// What screen readers say about the connection. The headline on the screen
/// ("is chilling", "powered up") is a joke told in two halves; this says the
/// same in plain words.
extension SpokenConnection on ConnectionStatus {
  /// The state, e.g. "Connected".
  String spokenState(AppLocalizations l10n) => switch (this) {
    ConnectionStatus.disconnected => l10n.disconnected,
    ConnectionStatus.loading || ConnectionStatus.analyzing => l10n.connecting,
    ConnectionStatus.connected => l10n.connected,
    ConnectionStatus.disconnecting => l10n.spokenDisconnecting,
    ConnectionStatus.error => l10n.vpnNoticeFailed,
    ConnectionStatus.noInternet => l10n.networkStatusOffline,
    ConnectionStatus.coreDown => l10n.spokenCoreDown,
  };

  /// What pressing the shield does now, e.g. "Disconnect".
  String spokenAction(AppLocalizations l10n) => switch (this) {
    ConnectionStatus.loading ||
    ConnectionStatus.analyzing => l10n.spokenStopConnecting,
    ConnectionStatus.connected ||
    ConnectionStatus.disconnecting => l10n.disconnect,
    ConnectionStatus.disconnected ||
    ConnectionStatus.error ||
    ConnectionStatus.noInternet ||
    ConnectionStatus.coreDown => l10n.connect,
  };

  /// Whether pressing the shield does anything now.
  bool get shieldWorks => switch (this) {
    ConnectionStatus.loading ||
    ConnectionStatus.disconnecting ||
    ConnectionStatus.coreDown => false,
    _ => true,
  };
}
