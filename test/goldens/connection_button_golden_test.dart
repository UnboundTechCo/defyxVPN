// Golden: ConnectionButton in each connection state, on a phone and a TV.
// Pins its look before it is split into rings, shield, icon and timer.
import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_button.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'golden_harness.dart';

class _FixedStatus extends ConnectionStateNotifier {
  _FixedStatus(this.status);

  final ConnectionStatus status;

  // Starts the event listener as the real notifier does, then sets the fixed
  // status through the state setter.
  @override
  ConnectionState build() {
    super.build();
    return state = ConnectionState(
      status: status,
      connectedAt: status == ConnectionStatus.connected ? DateTime.now() : null,
    );
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final device in GoldenDevice.values) {
    for (final status in [
      ConnectionStatus.disconnected,
      ConnectionStatus.loading,
      ConnectionStatus.analyzing,
      ConnectionStatus.connected,
      ConnectionStatus.error,
      ConnectionStatus.noInternet,
    ]) {
      testWidgets('${status.name} on ${device.name}', (tester) async {
        await pumpGolden(
          tester,
          Center(child: ConnectionButton(onTap: () {})),
          device: device,
          overrides: [
            connectionStateProvider.overrideWith(() => _FixedStatus(status)),
          ],
        );
        await expectLater(
          find.byType(ConnectionButton),
          matchesGoldenFile(
            goldenFile('connection_button_${status.name}', device),
          ),
        );
        // Stops the connected timer before the test ends.
        await tester.pumpWidget(const SizedBox());
      }, skip: goldenSkip != false);
    }
  }
}
