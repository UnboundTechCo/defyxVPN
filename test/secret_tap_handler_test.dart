import 'package:defyx_vpn/core/platform/alert_service.dart';
import 'package:defyx_vpn/features/home/presentation/secret_tap_handler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAlerts implements AlertService {
  int heartbeats = 0;

  @override
  Future<void> heartbeat() async => heartbeats++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('seven quick taps open the logs once', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    final alerts = _FakeAlerts();
    var opened = 0;
    final handler = SecretTapHandler((_) => opened++, alertService: alerts);

    for (var i = 0; i < 6; i++) {
      handler.handleSecretTap(context);
    }
    expect(opened, 0);

    handler.handleSecretTap(context);
    expect(opened, 1);
    expect(alerts.heartbeats, 1);

    // The count starts over after opening.
    for (var i = 0; i < 6; i++) {
      handler.handleSecretTap(context);
    }
    expect(opened, 1);
  });

  testWidgets('reset clears the taps so far', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    var opened = 0;
    final handler = SecretTapHandler(
      (_) => opened++,
      alertService: _FakeAlerts(),
    );

    for (var i = 0; i < 6; i++) {
      handler.handleSecretTap(context);
    }
    handler.reset();
    handler.handleSecretTap(context);
    expect(opened, 0);
  });
}
