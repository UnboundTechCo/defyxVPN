import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/shared/services/desktop_error_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

/// The preferences, and whether what was stored was lost on the way.
typedef LoadedPreferences = ({SharedPreferences prefs, bool settingsLost});

/// Loads SharedPreferences at start-up without ever failing, so main()
/// always reaches runApp.
///
/// On Windows and Linux the preferences are one JSON file in the
/// application support directory, which the plugin rewrites in place. A
/// write cut short (the app killed, Windows shut down with the app in the
/// tray, a power cut) leaves the file truncated or full of NUL bytes, and
/// the plugin then throws on every start: the window stayed white until the
/// user deleted the folder. Such a file is moved aside to
/// `shared_preferences.json.corrupt` and the app starts with the defaults.
///
/// A file that reads as JSON is never moved, whatever the error was. If the
/// preferences still don't load, they are kept in memory for this run, and
/// the file is tried again on the next start.
class PreferencesLoader {
  PreferencesLoader._();

  static const fileName = 'shared_preferences.json';
  static const corruptFileName = '$fileName.corrupt';

  static Future<LoadedPreferences> load() => loadWith(
    getInstance: SharedPreferences.getInstance,
    preferencesFile: _preferencesFile,
    useMemory: _useMemory,
  );

  @visibleForTesting
  static Future<LoadedPreferences> loadWith({
    required Future<SharedPreferences> Function() getInstance,
    required Future<File?> Function() preferencesFile,
    required void Function() useMemory,
  }) async {
    try {
      return (prefs: await getInstance(), settingsLost: false);
    } catch (e, stack) {
      await _log('SharedPreferences.getInstance', e, stack);
    }

    var settingsLost = false;
    try {
      final file = await preferencesFile();
      if (file != null && _isCorrupt(file)) {
        await file.rename('${file.parent.path}${Platform.pathSeparator}'
            '$corruptFileName');
        settingsLost = true;
        await _log(
          'PreferencesLoader',
          'moved the unreadable ${file.path} to $corruptFileName',
        );
      }
      return (prefs: await getInstance(), settingsLost: settingsLost);
    } catch (e, stack) {
      await _log('PreferencesLoader', e, stack);
    }

    useMemory();
    await _log('PreferencesLoader', 'kept the preferences in memory');
    return (prefs: await getInstance(), settingsLost: true);
  }

  /// Whether the file isn't what the plugin can read: UTF-8 JSON, or empty.
  /// False when it can't be read at all (a virus scanner holding it, say):
  /// that is no reason to throw it away.
  static bool _isCorrupt(File file) {
    final List<int> bytes;
    try {
      if (!file.existsSync()) return false;
      bytes = file.readAsBytesSync();
    } on FileSystemException {
      return false;
    }
    if (bytes.isEmpty) return false;
    try {
      json.decode(utf8.decode(bytes));
      return false;
    } on FormatException {
      return true;
    }
  }

  /// Where shared_preferences_windows and shared_preferences_linux keep
  /// them. Elsewhere the platform's own store does, and nothing is moved.
  static Future<File?> _preferencesFile() async {
    if (!Platform.isWindows && !Platform.isLinux) return null;
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  static void _useMemory() {
    SharedPreferencesStorePlatform.instance =
        InMemorySharedPreferencesStore.empty();
  }

  static Future<void> _log(String context, Object error, [StackTrace? stack]) {
    debugPrint('$context: $error');
    return DesktopErrorLogger().logError(context, error, stack);
  }
}
