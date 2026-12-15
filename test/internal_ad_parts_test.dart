import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_connection_policy.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_url.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only http and https pictures may load', () {
    expect(isWebImageUrl('https://ads.example/a.png'), isTrue);
    expect(isWebImageUrl('http://ads.example/a.png'), isTrue);
    expect(isWebImageUrl(''), isFalse);
    expect(isWebImageUrl('file:///a.png'), isFalse);
    expect(isWebImageUrl('ads.example/a.png'), isFalse);
  });

  test('an ad on connect, cleared on disconnect, nothing otherwise', () {
    for (final previous in ConnectionStatus.values) {
      for (final current in ConnectionStatus.values) {
        final expected =
            current == ConnectionStatus.connected &&
                previous != ConnectionStatus.connected
            ? InternalAdAction.showAfterDelay
            : current == ConnectionStatus.disconnected &&
                  previous == ConnectionStatus.connected
            ? InternalAdAction.clear
            : InternalAdAction.none;
        expect(internalAdActionFor(previous, current), expected);
      }
    }
    expect(
      internalAdActionFor(
        ConnectionStatus.analyzing,
        ConnectionStatus.connected,
      ),
      InternalAdAction.showAfterDelay,
    );
    expect(
      internalAdActionFor(
        ConnectionStatus.disconnecting,
        ConnectionStatus.disconnected,
      ),
      InternalAdAction.none,
    );
  });
}
