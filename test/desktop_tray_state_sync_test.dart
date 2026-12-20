import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tray_state_sync.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('desktop tray follows connection state changes from the app', () async {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(const MethodChannel('com.defyx.vpn'), (
      call,
    ) async {
      calls.add(call);
      return true;
    });
    messenger.setMockStreamHandler(
      const EventChannel('com.defyx.vpn_events'),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
    DesktopTrayStateSync.platformOverride = true;
    addTearDown(() {
      DesktopTrayStateSync.platformOverride = null;
      messenger.setMockMethodCallHandler(
        const MethodChannel('com.defyx.vpn'),
        null,
      );
      messenger.setMockStreamHandler(
        const EventChannel('com.defyx.vpn_events'),
        null,
      );
    });

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(connectionStateProvider.notifier);
    notifier.setLoading();
    notifier.setConnected();
    await pumpEventQueue();

    expect(calls.map((call) => call.method), [
      'updateTrayState',
      'updateTrayState',
    ]);
    expect((calls[0].arguments as Map)['status'], 'loading');
    expect((calls[1].arguments as Map)['status'], 'connected');
  });
}
