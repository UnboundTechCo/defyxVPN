import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_time_store.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_timer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('formatElapsed pads hours, minutes and seconds', () {
    expect(formatElapsed(0), '00:00:00');
    expect(formatElapsed(59), '00:00:59');
    expect(formatElapsed(3661), '01:01:01');
    expect(formatElapsed(100 * 3600), '100:00:00');
  });

  test('storage keys are unchanged', () {
    expect(ConnectionTimeStore.connectionStartTimeKey, 'connection_start_time');
    expect(ConnectionTimeStore.lastSecondsCountKey, 'last_seconds_count');
    expect(ConnectionTimeStore.isConnectedKey, 'is_connected');
  });

  group('ConnectionTimeStore', () {
    const store = ConnectionTimeStore();

    test('nothing to load when the VPN was not connected', () async {
      SharedPreferences.setMockInitialValues({'last_seconds_count': 40});
      expect(await store.load(), isNull);
    });

    test('loads the last saved count first', () async {
      SharedPreferences.setMockInitialValues({
        'is_connected': true,
        'last_seconds_count': 40,
        'connection_start_time': 1,
      });
      expect(await store.load(), 40);
    });

    test('falls back to the start time', () async {
      final start = DateTime.now().millisecondsSinceEpoch - 5000;
      SharedPreferences.setMockInitialValues({
        'is_connected': true,
        'connection_start_time': start,
      });
      expect(await store.load(), inInclusiveRange(4, 6));
    });

    test('save keeps the first start time', () async {
      SharedPreferences.setMockInitialValues({'connection_start_time': 7});
      await store.save(12);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('connection_start_time'), 7);
      expect(prefs.getInt('last_seconds_count'), 12);
      expect(prefs.getBool('is_connected'), isTrue);
    });

    test('saving disconnected drops the start time', () async {
      SharedPreferences.setMockInitialValues({'connection_start_time': 7});
      await store.save(12, isConnected: false);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('connection_start_time'), isFalse);
      expect(prefs.getBool('is_connected'), isFalse);
    });

    test('clear forgets everything', () async {
      SharedPreferences.setMockInitialValues({
        'is_connected': true,
        'last_seconds_count': 40,
        'connection_start_time': 1,
      });
      await store.clear();
      expect(await store.load(), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('last_seconds_count'), isFalse);
    });
  });

  test('ConnectionTimer loads, resets and notifies', () async {
    SharedPreferences.setMockInitialValues({
      'is_connected': true,
      'last_seconds_count': 65,
    });
    final timer = ConnectionTimer();
    var notified = 0;
    timer.addListener(() => notified++);
    await timer.load();
    expect(timer.formattedTime, '00:01:05');
    await timer.reset();
    expect(timer.seconds, 0);
    expect(timer.formattedTime, '00:00:00');
    expect(notified, 1);
    timer.dispose();
  });
}
