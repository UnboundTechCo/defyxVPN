import 'package:defyx_vpn/app/app_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('design size follows the screen width breakpoints', () {
    expect(appDesignSize(const Size(390, 844)), const Size(393, 852));
    expect(appDesignSize(const Size(600, 900)), const Size(393, 852));
    expect(appDesignSize(const Size(601, 900)), const Size(768, 1024));
    expect(appDesignSize(const Size(901, 700)), const Size(1024, 768));
    expect(appDesignSize(const Size(1201, 800)), const Size(1440, 900));
  });
}
