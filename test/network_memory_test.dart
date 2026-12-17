// R4: the method that worked on a network is tried first there; nothing
// leaves the device, and old or extra networks are forgotten.

import 'package:defyx_vpn/features/vpn/application/network_memory_store.dart';
import 'package:defyx_vpn/features/vpn/domain/network_memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 16, 9);

void main() {
  test('the method that worked best here goes first, the rest keep order', () {
    final memory = NetworkMemory();
    const methods = ['Warp', 'Psiphon', 'Xray'];
    expect(memory.order('irancell', methods), methods);

    memory.record('irancell', 'WARP', ok: false, now: _now);
    memory.record('irancell', 'xray', ok: true, now: _now);
    expect(memory.order('IranCell', methods), ['Xray', 'Warp', 'Psiphon']);
    // Another network keeps the user's order.
    expect(memory.order('mci', methods), methods);

    // A method that never worked is not moved up.
    memory.record('mci', 'psiphon', ok: false, now: _now);
    expect(memory.order('mci', methods), methods);
  });

  test('forgets after 30 days and keeps at most 20 networks', () {
    final memory = NetworkMemory();
    memory.record('old', 'xray', ok: true, now: _now);
    for (var i = 0; i < 25; i++) {
      memory.record(
        'net$i',
        'xray',
        ok: true,
        now: _now.add(Duration(days: 31, minutes: i)),
      );
    }
    final kept = (memory.toJson()).keys.toSet();
    expect(kept, hasLength(NetworkMemory.maxNetworks));
    expect(kept.contains('old'), isFalse);
    expect(kept.contains('net24'), isTrue);
    expect(kept.contains('net0'), isFalse);
  });

  test('reads back what it saved, skipping what it cannot read', () {
    final memory = NetworkMemory()
      ..record('irancell', 'xray', ok: true, now: _now);
    final back = NetworkMemory.fromJson({
      ...memory.toJson(),
      'broken': {'xray': 'nope'},
      'odd': 5,
    });
    expect(back.toJson(), memory.toJson());
  });

  test('the store learns only once the attempt network is known', () async {
    SharedPreferences.setMockInitialValues({});
    var now = _now;
    final store = NetworkMemoryStore(clock: () => now);

    store.attemptStarted();
    await store.record('XRAY', ok: true); // No network yet: not counted.
    expect(await store.order('Warp,Xray'), 'Warp,Xray');

    store.noteNetwork('irancell');
    await store.record('XRAY', ok: true);
    expect(await store.order('Warp,Xray'), 'Xray,Warp');

    // Saved: a new store reads it back.
    final again = NetworkMemoryStore(clock: () => now)..noteNetwork('irancell');
    expect(await again.order('Warp,Xray'), 'Xray,Warp');

    // The network seen half a day ago may not be the one now.
    now = now.add(const Duration(hours: 13));
    expect(await store.order('Warp,Xray'), 'Warp,Xray');
  });
}
