import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/widgets/gradient_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('background reaches system bars while controls respect insets', (
    tester,
  ) async {
    const screenSize = Size(852, 393);
    const contentKey = ValueKey('safe content');
    tester.view.physicalSize = screenSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> checkLayout(ConnectionStatus status, double navInset) async {
      final insets = FakeViewPadding(left: 30, top: 24, bottom: navInset);
      tester.view.padding = insets;
      tester.view.viewPadding = insets;
      await tester.pumpWidget(
        MaterialApp(
          home: MainScreenBackground(
            tone: status.backgroundTone,
            child: const SafeArea(child: SizedBox.expand(key: contentKey)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byType(GradientBox)),
        Offset.zero & screenSize,
      );
      expect(
        tester.getRect(find.byKey(contentKey)),
        Rect.fromLTRB(30, 24, screenSize.width, screenSize.height - navInset),
      );
    }

    await checkLayout(ConnectionStatus.disconnected, 24);
    await checkLayout(ConnectionStatus.connected, 48);
  });
}
