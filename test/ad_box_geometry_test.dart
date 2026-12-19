import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/ad_box_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

// The shield tip is at 365 and the box would like to start 8 below it, at
// 373. The bottom limit is the screen height less 50 + 100 + 8 = 158.
({double top, double height}) _box(double screenHeight) => adBoxGeometry(
  shieldTip: 365,
  shieldSize: 120,
  screenHeight: screenHeight,
  topPadding: 50,
  navBarCovered: 100,
  gap: 8,
  fullHeight: 280,
  minHeight: 200,
);

void main() {
  test('a tall screen: full height, just below the shield', () {
    expect(_box(1000), (top: 373.0, height: 280.0));
  });

  test('a shorter screen shrinks the box first', () {
    // Bottom limit 622: 249 left under the shield.
    expect(_box(780), (top: 373.0, height: 249.0));
  });

  test('past the smallest height the box rises', () {
    // Bottom limit 542: a 200-high box starts at 342.
    expect(_box(700), (top: 342.0, height: 200.0));
  });

  test('it never covers more than a quarter of the shield', () {
    // Bottom limit 442 would put it at 242; it stops at 365 - 30.
    expect(_box(600), (top: 335.0, height: 200.0));
  });
}
