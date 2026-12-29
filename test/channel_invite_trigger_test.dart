// The one invitation to our Telegram channel: when it comes, and when it
// waits for a later connect.
import 'package:defyx_vpn/app/bootstrap/channel_invite_trigger.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/channel_invite_rig.dart';

void main() {
  for (final (code, url) in [
    ('en', 'https://t.me/defyxvpn'),
    ('fa', 'https://t.me/defyxvpn_fa'),
  ]) {
    testWidgets('$code: comes after the first connect and opens $url', (
      tester,
    ) async {
      final rig = await pumpChannelInvite(tester, locale: Locale(code));
      await rig.connect();
      expect(rig.invite, findsOneWidget);
      await tester.tap(find.text(rig.l10n.channelInviteOpen));
      await tester.pumpAndSettle();
      expect(rig.invite, findsNothing);
      expect(rig.launched, [url]);
    });
  }

  testWidgets('comes once, also when declined', (tester) async {
    final rig = await pumpChannelInvite(tester);
    await rig.connect();
    await tester.tap(find.text(rig.l10n.channelInviteDismiss));
    await tester.pumpAndSettle();
    expect(rig.launched, isEmpty);
    await rig.disconnect();
    await rig.connect();
    expect(rig.invite, findsNothing);
  });

  testWidgets('comes 3 seconds after the last connect', (tester) async {
    final rig = await pumpChannelInvite(tester);
    final connection = rig.container.read(connectionStateProvider.notifier);
    for (final change in [
      connection.setConnected,
      connection.setLoading,
      connection.setConnected,
    ]) {
      change();
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump();
    expect(rig.invite, findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(rig.invite, findsOneWidget);
  });

  testWidgets('comes when the app opens with the VPN on', (tester) async {
    final rig = await pumpChannelInvite(tester, connected: true);
    await tester.pump(ChannelInviteTrigger.delay);
    await tester.pumpAndSettle();
    expect(rig.invite, findsOneWidget);
  });

  testWidgets('not when the connection ends first', (tester) async {
    final rig = await pumpChannelInvite(tester);
    rig.container.read(connectionStateProvider.notifier).setConnected();
    await tester.pump(const Duration(seconds: 1));
    await rig.disconnect();
    await tester.pump(ChannelInviteTrigger.delay);
    await tester.pumpAndSettle();
    expect(rig.invite, findsNothing);
  });

  testWidgets('waits for a later connect on another page', (tester) async {
    final rig = await pumpChannelInvite(tester);
    rig.router.go(DefyxVPNRoutes.settings.route);
    await tester.pumpAndSettle();
    await rig.connect();
    expect(rig.invite, findsNothing);

    rig.router.go(DefyxVPNRoutes.main.route);
    await rig.disconnect();
    await rig.connect();
    expect(rig.invite, findsOneWidget);
  });

  testWidgets('waits for a later connect behind another dialog', (
    tester,
  ) async {
    final rig = await pumpChannelInvite(tester);
    showDialog<void>(
      context: rootNavigatorKey.currentContext!,
      builder: (_) => const Dialog(child: Text('other')),
    );
    await rig.connect();
    expect(find.text('other'), findsOneWidget);
    expect(rig.invite, findsNothing);

    rootNavigatorKey.currentState!.pop();
    await rig.disconnect();
    await rig.connect();
    expect(rig.invite, findsOneWidget);
  });

  testWidgets('waits while the app is in the background', (tester) async {
    final rig = await pumpChannelInvite(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    addTearDown(tester.binding.resetInternalState);
    await rig.connect();
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(rig.invite, findsNothing);
  });

  testWidgets('never on TV', (tester) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    final rig = await pumpChannelInvite(tester);
    await rig.connect();
    expect(rig.invite, findsNothing);
  });
}
