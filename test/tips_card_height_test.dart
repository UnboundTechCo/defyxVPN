import 'package:defyx_vpn/features/home/presentation/widgets/tips/tips_parts.dart';
import 'package:flutter_test/flutter_test.dart';

double _height(double? measured) => tipsCardHeight(
  measured: measured,
  minHeight: 120,
  overhead: 75,
  borderWidth: 1,
);

void main() {
  test('unmeasured content gets the smallest card', () {
    expect(_height(null), 120);
  });

  test('measured content adds the overhead and both borders', () {
    expect(_height(100), 177);
  });

  test('short content never shrinks the card below the minimum', () {
    expect(_height(10), 120);
  });
}
