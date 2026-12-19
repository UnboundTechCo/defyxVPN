import 'package:defyx_vpn/features/settings/presentation/widgets/settings_screen/horizontal_visibility.dart';
import 'package:flutter_test/flutter_test.dart';

HorizontalVisibility _card(double left, {double scrollOffset = 0}) =>
    HorizontalVisibility(
      left: left,
      width: 100,
      scrollOffset: scrollOffset,
      viewportWidth: 300,
    );

void main() {
  test('a card whose centre is on screen is visible', () {
    expect(_card(0).isCenterVisible, isTrue);
    expect(_card(240).isCenterVisible, isTrue); // centre at 290
  });

  test('a card whose centre is past either edge is not', () {
    expect(_card(260).isCenterVisible, isFalse); // centre at 310
    expect(_card(-60).isCenterVisible, isFalse); // centre at -10
  });

  test('visibility accounts for the scroll offset', () {
    // On screen at 100 after scrolling 200: content centre 350, view 200–500.
    expect(_card(100, scrollOffset: 200).isCenterVisible, isTrue);
  });

  test('centeringOffset puts the card centre in the middle', () {
    expect(_card(400).centeringOffset, 300); // centre 450 - 150
    expect(_card(100, scrollOffset: 200).centeringOffset, 200);
  });
}
