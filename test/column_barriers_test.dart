import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/app/desktop/column_barriers.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

class _Connected extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.connected);
}

final _navigator = GlobalKey<NavigatorState>();

/// The app's frame in a window wider than its column, its navigator
/// watched as the app's router watches it.
Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [connectionStateProvider.overrideWith(_Connected.new)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: _navigator,
        navigatorObservers: [container.read(columnBarriersProvider).observer()],
        builder: appFrameBuilder,
        home: const SizedBox.expand(),
      ),
    ),
  );
}

void _openDialog() => showDialog<void>(
  context: _navigator.currentContext!,
  builder: (_) => const Center(child: SizedBox.square(dimension: 100)),
);

/// What the two sides beside the column are dimmed with.
List<Color> _sides(WidgetTester tester) => [
  for (final box in tester.widgetList<ColoredBox>(
    find.descendant(
      of: find.byType(ColumnBarrierShade),
      matching: find.byType(ColoredBox),
    ),
  ))
    box.color,
];

/// The barrier the dialog draws over the column.
Color? _column(WidgetTester tester) =>
    tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color;

void main() {
  testWidgets('the sides dim with a dialog, as the column does', (
    tester,
  ) async {
    await _pump(tester);

    _openDialog();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final fadingIn = _column(tester);
    expect(fadingIn, isNot(Colors.black54));
    expect(_sides(tester), [fadingIn, fadingIn]);

    await tester.pumpAndSettle();
    expect(_sides(tester), [Colors.black54, Colors.black54]);
  }, variant: _windows);

  testWidgets('the sides clear as the dialog closes', (tester) async {
    await _pump(tester);
    _openDialog();
    await tester.pumpAndSettle();

    _navigator.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final fadingOut = _column(tester);
    expect(fadingOut, isNot(Colors.black54));
    expect(_sides(tester), [fadingOut, fadingOut]);

    await tester.pumpAndSettle();
    expect(find.byType(ColumnBarrierShade), findsNothing);
  }, variant: _windows);

  testWidgets('a route removed without a transition clears them at once', (
    tester,
  ) async {
    await _pump(tester);
    _openDialog();
    await tester.pumpAndSettle();
    final dialog = ModalRoute.of(tester.element(find.byType(SizedBox).last))!;

    _navigator.currentState!.removeRoute(dialog);
    await tester.pump();

    expect(find.byType(ColumnBarrierShade), findsNothing);
  }, variant: _windows);

  testWidgets('a page, without a barrier, leaves them as they are', (
    tester,
  ) async {
    await _pump(tester);

    _navigator.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SizedBox.expand()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ColumnBarrierShade), findsNothing);
  }, variant: _windows);
}
