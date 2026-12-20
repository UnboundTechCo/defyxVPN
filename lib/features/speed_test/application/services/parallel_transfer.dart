import 'package:defyx_vpn/features/speed_test/data/transfer_sample.dart';

/// Runs [transfer] on [streams] connections at once and returns them as one
/// sample: all their bytes over the time until the last one finished.
///
/// Fails as soon as any of them fails; a partial result would understate
/// the speed by the time spent waiting for the failure.
Future<TransferSample> runParallel(
  int streams,
  Future<TransferSample> Function() transfer, {
  Duration Function()? clock,
}) async {
  final elapsed = clock ?? _stopwatchClock();
  final start = elapsed();
  final samples = await Future.wait(
    List.generate(streams < 1 ? 1 : streams, (_) => transfer()),
    eagerError: true,
  );
  final bytes = samples.fold<int>(0, (sum, sample) => sum + sample.bytes);
  return TransferSample(bytes: bytes, duration: elapsed() - start);
}

Duration Function() _stopwatchClock() {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
}
