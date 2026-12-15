import 'package:flutter/material.dart';

/// The colour a log line shows in: errors red, warnings and session
/// markers orange, steps green, debug lines blue.
Color logLineColor(String log) {
  Color textColor = Colors.black87;

  if (log.contains('ERROR') || log.contains('error')) {
    textColor = Colors.red[700]!;
  } else if (log.contains('WARNING') ||
      log.contains('NEW SESSION') ||
      log.contains('Warp client stopped gracefully') ||
      log.contains('Starting Warp with config')) {
    textColor = Colors.orange[800]!;
  } else if (log.contains('STEP')) {
    textColor = Colors.green[700]!;
  } else if (log.contains('DEBUG')) {
    textColor = Colors.blue[700]!;
  }
  return textColor;
}
