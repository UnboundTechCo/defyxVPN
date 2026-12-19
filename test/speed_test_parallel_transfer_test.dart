import 'package:defyx_vpn/features/speed_test/application/services/parallel_transfer.dart';
import 'package:defyx_vpn/features/speed_test/data/transfer_sample.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('runParallel', () {
    test('adds the bytes of every stream over the wall time', () async {
      var now = Duration.zero;
      var started = 0;
      final sample = await runParallel(4, () async {
        started++;
        now = const Duration(seconds: 2);
        return const TransferSample(
          bytes: 1000000,
          duration: Duration(seconds: 2),
        );
      }, clock: () => now);

      expect(started, 4);
      expect(sample.bytes, 4000000);
      expect(sample.duration, const Duration(seconds: 2));
    });

    test('fails when one stream fails', () async {
      var call = 0;
      final result = runParallel(3, () async {
        call++;
        if (call == 2) throw StateError('stalled');
        return const TransferSample(bytes: 1, duration: Duration(seconds: 1));
      });

      await expectLater(result, throwsStateError);
    });

    test('runs at least one stream', () async {
      var started = 0;
      await runParallel(0, () async {
        started++;
        return const TransferSample(bytes: 1, duration: Duration(seconds: 1));
      });

      expect(started, 1);
    });
  });
}
