import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final t0 = DateTime(2026, 12, 18, 10);

  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));

  test(
    'the store keeps where a connection was saved to, then drops it',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = UsageHistoryStore(now: () => t0);
      expect(await store.loadCountedUntil(), isNull);
      await store.saveCountedUntil(at(300));
      expect(await store.loadCountedUntil(), at(300));
      await store.saveCountedUntil(null);
      expect(await store.loadCountedUntil(), isNull);
    },
  );

  test('the store prunes, and clear removes everything', () async {
    SharedPreferences.setMockInitialValues({});
    final store = UsageHistoryStore(now: () => t0);
    await store.update(
      (h) => h
          .addProtected(DateTime(2026, 11, 1, 9), DateTime(2026, 11, 1, 10))
          .addProtected(t0, t0.add(const Duration(hours: 1))),
    );
    expect((await store.load()).days, hasLength(1));
    await store.clear();
    expect((await store.load()).days, isEmpty);
    SharedPreferences.setMockInitialValues({UsageHistoryStore.key: '{oops'});
    expect((await UsageHistoryStore().load()).days, isEmpty);
  });
}
