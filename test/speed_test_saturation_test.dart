import 'package:defyx_vpn/features/speed_test/application/services/bandwidth_measurement_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const slow = Duration(seconds: 4);
  const fast = Duration(milliseconds: 500);

  test('a slow link ends after a short step of slow transfers', () {
    expect(BandwidthMeasurementService.isSaturated([slow, slow], 2), isTrue);
  });

  test('a longer step needs three slow transfers in a row', () {
    expect(BandwidthMeasurementService.isSaturated([slow, slow], 3), isFalse);
    expect(
      BandwidthMeasurementService.isSaturated([slow, slow, slow], 3),
      isTrue,
    );
    expect(
      BandwidthMeasurementService.isSaturated([slow, fast, slow], 3),
      isFalse,
    );
  });

  test('fast transfers never end the direction', () {
    expect(BandwidthMeasurementService.isSaturated([fast, fast], 2), isFalse);
  });
}
