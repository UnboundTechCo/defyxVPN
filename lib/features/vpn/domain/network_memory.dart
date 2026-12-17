/// R4 (market-backend docs/growth/RECOMMENDATIONS_PLAN.md): which connection
/// method worked on which network, kept on this device only, so the method
/// that works here is tried first. A network is the provider name the core
/// looks up (its `asn`). Nothing of this is sent anywhere.
class MethodTally {
  MethodTally({this.ok = 0, this.failed = 0, required this.last});

  int ok;
  int failed;
  DateTime last;

  /// The success rate with one success and one failure assumed, so one
  /// lucky try does not outrank a long record.
  double get rate => (ok + 1) / (ok + failed + 2);

  Map<String, Object> toJson() => {
    'ok': ok,
    'failed': failed,
    'last': last.millisecondsSinceEpoch,
  };

  static MethodTally? fromJson(Object? json) {
    if (json is! Map) return null;
    final ok = json['ok'], failed = json['failed'], last = json['last'];
    if (ok is! int || failed is! int || last is! int) return null;
    return MethodTally(
      ok: ok,
      failed: failed,
      last: DateTime.fromMillisecondsSinceEpoch(last),
    );
  }
}

class NetworkMemory {
  NetworkMemory([Map<String, Map<String, MethodTally>>? byNetwork])
    : _byNetwork = byNetwork ?? {};

  /// Networks remembered at most; the least recently used go first.
  static const maxNetworks = 20;

  /// What happened longer ago than this is forgotten.
  static const keepFor = Duration(days: 30);

  final Map<String, Map<String, MethodTally>> _byNetwork;

  static String _key(String value) => value.trim().toLowerCase();

  void record(
    String network,
    String method, {
    required bool ok,
    required DateTime now,
  }) {
    if (network.trim().isEmpty || method.trim().isEmpty) return;
    final methods = _byNetwork.putIfAbsent(_key(network), () => {});
    final tally = methods.putIfAbsent(
      _key(method),
      () => MethodTally(last: now),
    );
    ok ? tally.ok++ : tally.failed++;
    tally.last = now;
    prune(now);
  }

  /// [methods] with the one that worked best on [network] first, when it has
  /// worked there and does better than the first one; the others keep their
  /// order. Unchanged otherwise.
  List<String> order(String network, List<String> methods) {
    final known = _byNetwork[_key(network)];
    if (known == null || methods.length < 2) return methods;
    double rateOf(String method) => known[_key(method)]?.rate ?? 0.5;
    var best = 0;
    for (var i = 1; i < methods.length; i++) {
      final tally = known[_key(methods[i])];
      if (tally != null && tally.ok > 0 && tally.rate > rateOf(methods[best])) {
        best = i;
      }
    }
    if (best == 0) return methods;
    return [methods[best], ...methods.where((m) => m != methods[best])];
  }

  void prune(DateTime now) {
    for (final methods in _byNetwork.values) {
      methods.removeWhere((_, t) => now.difference(t.last) > keepFor);
    }
    _byNetwork.removeWhere((_, methods) => methods.isEmpty);
    if (_byNetwork.length <= maxNetworks) return;
    DateTime lastOf(String network) => _byNetwork[network]!.values
        .map((t) => t.last)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final byAge = _byNetwork.keys.toList()
      ..sort((a, b) => lastOf(b).compareTo(lastOf(a)));
    for (final network in byAge.skip(maxNetworks)) {
      _byNetwork.remove(network);
    }
  }

  Map<String, Object> toJson() => {
    for (final network in _byNetwork.entries)
      network.key: {
        for (final method in network.value.entries)
          method.key: method.value.toJson(),
      },
  };

  /// What [json] holds; a part that can't be read is left out.
  factory NetworkMemory.fromJson(Object? json) {
    final memory = NetworkMemory();
    if (json is! Map) return memory;
    for (final network in json.entries) {
      final methods = network.value;
      if (network.key is! String || methods is! Map) continue;
      for (final method in methods.entries) {
        final tally = MethodTally.fromJson(method.value);
        if (method.key is! String || tally == null) continue;
        memory._byNetwork.putIfAbsent(
          network.key as String,
          () => {},
        )[method.key as String] = tally;
      }
    }
    return memory;
  }
}
