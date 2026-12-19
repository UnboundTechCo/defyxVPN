import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether a flowline is being loaded, from any caller: the Preferences tab
/// spins while it is, and only then.
final flowlineLoadingProvider = NotifierProvider<FlowlineLoading, bool>(
  FlowlineLoading.new,
);

class FlowlineLoading extends Notifier<bool> {
  int _running = 0;

  @override
  bool build() => false;

  /// Runs [load], counted as loading until it ends, however it ends.
  /// Overlapping loads keep it on until the last one ends.
  Future<T> track<T>(Future<T> Function() load) async {
    _running++;
    state = true;
    try {
      return await load();
    } finally {
      _running--;
      state = _running > 0;
    }
  }
}
