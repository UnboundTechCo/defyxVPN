import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/marketplace_usage_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('whole volumes have no decimals', () {
    expect(formatVolume(5), '5');
    expect(formatVolume(0), '0');
  });

  test('thousands are separated by commas', () {
    expect(formatVolume(1140), '1,140');
    expect(formatVolume(1140.5), '1,140.5');
    expect(formatVolume(999), '999');
  });

  test('other volumes keep one decimal', () {
    expect(formatVolume(2.5), '2.5');
    expect(formatVolume(2.46), '2.5');
    expect(formatVolume(0.04), '0.0');
  });
}
