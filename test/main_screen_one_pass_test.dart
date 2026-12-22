import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/features/home/presentation/screens/main_screen.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goldens/golden_harness.dart';
import 'helpers/main_screen_rig.dart';

/// Shapes Impeller draws as SDFs on Windows when they are anti-aliased.
/// Filled with a gradient, each one takes a chain of offscreen passes (see
/// GradientBox), on every frame the pulse around the shield moves.
const _sdfShapes = {
  #drawRect,
  #drawRRect,
  #drawDRRect,
  #drawCircle,
  #drawOval,
  #drawLine,
  #drawRSuperellipse,
};

bool _isGradient(Symbol method, List<dynamic> arguments) =>
    _sdfShapes.contains(method) && (arguments.last as Paint).shader != null;

void main() {
  // Every feature the page can show.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  for (final status in [
    ConnectionStatus.disconnected,
    ConnectionStatus.connected,
  ]) {
    testWidgets('the ${status.name} VPN page fills its gradients in one pass', (
      tester,
    ) async {
      await pumpMainScreen(tester, device: GoldenDevice.phone, status: status);
      final page = find.byType(MainScreen);

      // The background is one of them.
      expect(page, paints..something(_isGradient));
      expect(
        page,
        paints..everything((method, arguments) {
          if (_isGradient(method, arguments) &&
              (arguments.last as Paint).isAntiAlias) {
            throw 'it fills an anti-aliased shape with a gradient '
                '($method), which Impeller on Windows draws through '
                'offscreen passes on every frame: use GradientBox';
          }
          return true;
        }),
      );
      await unmountMainScreen(tester);
    });
  }
}
