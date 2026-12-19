import 'package:defyx_vpn/features/ads/application/ad_strategy_selector.dart';
import 'package:defyx_vpn/features/ads/domain/ad_environment.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:flutter_test/flutter_test.dart';

AdSlot _slot(
  conn.ConnectionStatus status, {
  bool switching = false,
  bool inHouse = false,
  bool hasGoogle = true,
  bool googleShowing = false,
}) => selectAdSlot(
  status: status,
  switching: switching,
  inHouseShowing: () => inHouse,
  hasGoogle: hasGoogle,
  googleShowing: googleShowing,
);

void main() {
  const s = conn.ConnectionStatus.values;

  test('AdMob users: the AdMob ad from the tap to connected', () {
    expect(_slot(conn.ConnectionStatus.disconnected), AdSlot.none);
    expect(
      _slot(conn.ConnectionStatus.disconnected, googleShowing: true),
      AdSlot.google,
    );
    expect(_slot(conn.ConnectionStatus.loading), AdSlot.google);
    expect(_slot(conn.ConnectionStatus.analyzing), AdSlot.google);
    expect(_slot(conn.ConnectionStatus.connected), AdSlot.inHouse);
    expect(
      _slot(conn.ConnectionStatus.connected, googleShowing: true),
      AdSlot.google,
    );
  });

  test('without AdMob: in-house ads only while connected', () {
    for (final status in s) {
      expect(
        _slot(status, hasGoogle: false),
        status == conn.ConnectionStatus.connected
            ? AdSlot.inHouse
            : AdSlot.none,
      );
    }
  });

  test('an in-house ad stays through a DXcore switch', () {
    expect(
      _slot(conn.ConnectionStatus.analyzing, switching: true, inHouse: true),
      AdSlot.inHouse,
    );
    expect(
      _slot(conn.ConnectionStatus.analyzing, switching: true),
      AdSlot.google,
    );
  });

  test('the in-house check is only asked during a switch', () {
    var asked = 0;
    selectAdSlot(
      status: conn.ConnectionStatus.connected,
      switching: true,
      inHouseShowing: () => ++asked > 0,
      hasGoogle: true,
      googleShowing: false,
    );
    expect(asked, 0);
  });

  test('return ad: connected, allowed, nothing on screen, 5 minutes on', () {
    final now = DateTime(2026, 1, 1, 12);
    bool due({
      bool allowed = true,
      conn.ConnectionStatus status = conn.ConnectionStatus.connected,
      bool onScreen = false,
      DateTime? last,
    }) => returnAdDue(
      adsAllowed: allowed,
      status: status,
      adOnScreen: onScreen,
      lastAdShownAt: last,
      now: now,
    );

    expect(returnAdInterval, const Duration(minutes: 5));
    expect(due(), isTrue);
    expect(due(allowed: false), isFalse);
    expect(due(status: conn.ConnectionStatus.disconnected), isFalse);
    expect(due(onScreen: true), isFalse);
    expect(due(last: now.subtract(const Duration(minutes: 4))), isFalse);
    expect(due(last: now.subtract(const Duration(minutes: 5))), isTrue);
  });

  test('environments compare by value', () {
    const a = AdEnvironment(
      adMobIsDisabled: false,
      isMobilePlatform: true,
      shouldInitializeAdMob: true,
    );
    const b = AdEnvironment(
      adMobIsDisabled: false,
      isMobilePlatform: true,
      shouldInitializeAdMob: true,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });
}
