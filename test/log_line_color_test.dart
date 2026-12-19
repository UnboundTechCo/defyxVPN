import 'package:defyx_vpn/features/logs/presentation/log_line_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('errors are red, even when they also say STEP', () {
    expect(logLineColor('STEP 2 ERROR'), Colors.red[700]);
    expect(logLineColor('an error happened'), Colors.red[700]);
  });

  test('warnings and session markers are orange', () {
    expect(logLineColor('WARNING: slow'), Colors.orange[800]);
    expect(logLineColor('--- NEW SESSION ---'), Colors.orange[800]);
    expect(logLineColor('Starting Warp with config x'), Colors.orange[800]);
  });

  test('steps are green and debug lines blue', () {
    expect(logLineColor('STEP 1'), Colors.green[700]);
    expect(logLineColor('DEBUG tick'), Colors.blue[700]);
  });

  test('anything else is near-black', () {
    expect(logLineColor('connected'), Colors.black87);
  });
}
