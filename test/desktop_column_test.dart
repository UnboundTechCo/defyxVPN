import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/layout/tone_gradient.dart';
import 'package:defyx_vpn/shared/widgets/gradient_box.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _desktops = TargetPlatformVariant({
  TargetPlatform.windows,
  TargetPlatform.linux,
  TargetPlatform.macOS,
});

class _Connected extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.connected);
}

/// Stands in for the app's routes: the screen it is given, and a state
/// that must outlive a resize.
class _App extends StatefulWidget {
  const _App();

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

/// Pumps [_App] in a [size] window, through the app's frame.
Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [connectionStateProvider.overrideWith(_Connected.new)],
      child: const MaterialApp(builder: appFrameBuilder, home: _App()),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _app(WidgetTester tester) => tester.getRect(find.byType(_App));

Size _appScreen(WidgetTester tester) =>
    MediaQuery.sizeOf(tester.element(find.byType(_App)));

void main() {
  testWidgets('fills the window it opens in', (tester) async {
    await _pump(tester, const Size(400, 700));

    expect(_app(tester), const Rect.fromLTWH(0, 0, 400, 700));
    expect(_appScreen(tester), const Size(400, 700));
  }, variant: _desktops);

  testWidgets('keeps its width, centered, in a wider window', (tester) async {
    await _pump(tester, const Size(1000, 700));

    expect(_app(tester), const Rect.fromLTWH(300, 0, 400, 700));
    expect(_appScreen(tester), const Size(400, 700));
  }, variant: _desktops);

  testWidgets('grows evenly with a larger window', (tester) async {
    // 1.5 times the default window each way, and more to the sides.
    await _pump(tester, const Size(1200, 1050));

    expect(_app(tester), const Rect.fromLTWH(300, 0, 600, 1050));
    expect(_appScreen(tester), const Size(600, 1050));
  }, variant: _desktops);

  testWidgets('keeps the app\'s state as the window is resized', (
    tester,
  ) async {
    await _pump(tester, const Size(400, 700));
    final state = tester.state(find.byType(_App));

    await _pump(tester, const Size(1600, 900));
    await _pump(tester, const Size(400, 700));

    expect(tester.state(find.byType(_App)), same(state));
  }, variant: _desktops);

  testWidgets('paints the sides in the connection\'s tone', (tester) async {
    await _pump(tester, const Size(1000, 700));

    final sides = tester.widgetList<GradientBox>(find.byType(GradientBox));
    expect(sides, hasLength(2));
    for (final side in sides) {
      expect(side.gradient, toneGradient(BackgroundTone.connected));
    }
    expect(
      tester.getSize(find.byType(GradientBox).first),
      const Size(300, 700),
    );
  }, variant: _desktops);

  testWidgets('leaves phones, tablets and TVs to fill the screen', (
    tester,
  ) async {
    await _pump(tester, const Size(1000, 700));

    expect(_app(tester), const Rect.fromLTWH(0, 0, 1000, 700));
    expect(find.byType(GradientBox), findsNothing);
  }, variant: TargetPlatformVariant.mobile());
}
