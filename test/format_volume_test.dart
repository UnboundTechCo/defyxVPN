import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/marketplace_usage_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('whole volumes have no decimals', () {
    expect(formatVolume(5), '5');
    expect(formatVolume(0), '0');
  });

  test('other volumes keep one decimal', () {
    expect(formatVolume(2.5), '2.5');
    expect(formatVolume(2.46), '2.5');
    expect(formatVolume(0.04), '0.0');
  });
}
