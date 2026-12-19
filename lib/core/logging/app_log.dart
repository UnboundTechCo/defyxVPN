import 'package:flutter/foundation.dart';

/// How much a line matters, lowest first.
enum LogLevel { debug, info, warning, error }

/// The app's developer console output, in place of calling `debugPrint`
/// directly.
///
/// - [debug]: detail for tracing a flow.
/// - [info]: a step worth seeing in a normal run.
/// - [warning]: something went wrong and the app carries on.
/// - [error]: an operation failed.
///
/// Lines go through `debugPrint`, which main silences in release builds, so
/// a release build prints none of them. They never go into `Log`, the log
/// screen that users copy to support: these lines can carry storage keys,
/// server responses and stack traces.
abstract final class AppLog {
  /// Lines below this level are dropped.
  static LogLevel minLevel = LogLevel.debug;

  static void debug(String message) => _print(LogLevel.debug, message);

  static void info(String message) => _print(LogLevel.info, message);

  static void warning(String message) => _print(LogLevel.warning, message);

  /// Prints [message] and, when given, [stack] after it.
  static void error(String message, [StackTrace? stack]) {
    if (!_print(LogLevel.error, message) || stack == null) return;
    debugPrintStack(stackTrace: stack);
  }

  static bool _print(LogLevel level, String message) {
    if (level.index < minLevel.index) return false;
    debugPrint(switch (level) {
      LogLevel.debug || LogLevel.info => message,
      LogLevel.warning => '[WARNING] $message',
      LogLevel.error => '[ERROR] $message',
    });
    return true;
  }
}
