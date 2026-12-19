import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;

/// Which ad the box shows.
enum AdSlot { none, google, inHouse }

/// The ad strategy that is active for [status].
///
/// [inHouseShowing] is only asked while a DXcore switch is under way.
AdSlot selectAdSlot({
  required conn.ConnectionStatus status,
  required bool switching,
  required bool Function() inHouseShowing,
  required bool hasGoogle,
  required bool googleShowing,
}) {
  // A DXcore switch keeps the tunnel up: an in-house ad on screen stays
  // through it, instead of vanishing until the reconnect.
  if (status == conn.ConnectionStatus.analyzing &&
      switching &&
      inHouseShowing()) {
    return AdSlot.inHouse;
  }
  if (hasGoogle) {
    // AdMob: from the connect tap through connecting and connected (the
    // ad shown at the tap stays for its countdown), and the ad shown
    // after a disconnect. Otherwise nothing while disconnected: the ad is
    // only loaded then, for the next tap. Connected without an AdMob ad
    // on screen: the in-house fallback.
    switch (status) {
      case conn.ConnectionStatus.disconnected:
        return googleShowing ? AdSlot.google : AdSlot.none;
      case conn.ConnectionStatus.loading:
      case conn.ConnectionStatus.analyzing:
        return AdSlot.google;
      case conn.ConnectionStatus.connected:
        return googleShowing ? AdSlot.google : AdSlot.inHouse;
      default:
        return AdSlot.none;
    }
  }
  // AdMob off here (e.g. Iran time zones): in-house ads while connected.
  return status == conn.ConnectionStatus.connected
      ? AdSlot.inHouse
      : AdSlot.none;
}

/// A connected user back in the app gets an in-house ad at most this
/// often, counted from the last ad of either kind.
const returnAdInterval = Duration(minutes: 5);

/// Whether a user back in the app gets an in-house ad: connected, ads
/// allowed, none on screen, and the last one [returnAdInterval] ago or
/// more (or none yet).
bool returnAdDue({
  required bool adsAllowed,
  required conn.ConnectionStatus status,
  required bool adOnScreen,
  required DateTime? lastAdShownAt,
  required DateTime now,
}) {
  if (!adsAllowed) return false;
  if (status != conn.ConnectionStatus.connected) return false;
  if (adOnScreen) return false;
  return lastAdShownAt == null ||
      now.difference(lastAdShownAt) >= returnAdInterval;
}
