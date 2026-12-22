import 'dart:collection';

import 'package:defyx_vpn/core/logging/log_redactor.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The app's log: the core's progress messages and the app's own lines, for
/// the log screen and for copying to support.
///
/// It was one String that every line was appended to, copying the whole
/// session's log each time: quadratic, on the UI thread, in the bursts of
/// lines a connect brings, and never trimmed. On slow Android TVs that kept
/// D-pad key events (which wait for Dart's answer) past the ANR limit. Lines
/// now go into a bounded list, and readers ask for what is new since their
/// last look ([linesSince]).
///
/// Users copy and share this log, so each line is stored redacted
/// ([redactLog]): no home folder names, addresses, host names or keys.
class Log {
  Log._internal();
  static final Log _instance = Log._internal();
  factory Log() => _instance;

  /// The newest lines kept.
  static const maxLines = 5000;

  final ListQueue<String> _lines = ListQueue<String>();

  // Lines ever added: the sequence number after the newest one. Never goes
  // back, so a reader's position stays valid across trimming and clearing.
  int _added = 0;

  /// The sequence number after the newest line, for [linesSince].
  int get position => _added;

  String getLogs() => _lines.join('\n');

  /// The lines added after [position] (an earlier [Log.position]) that are
  /// still kept, and the position to ask from next time.
  ({List<String> lines, int position}) linesSince(int position) {
    final oldest = _added - _lines.length;
    final skip = (position < oldest ? oldest : position) - oldest;
    return (
      lines: skip >= _lines.length ? const [] : _lines.skip(skip).toList(),
      position: _added,
    );
  }

  void clearLogs() => _lines.clear();

  void addLog(String log) {
    for (final line in log.split('\n')) {
      if (line.isEmpty) continue;
      _lines.addLast(redactLog(line));
      _added++;
    }
    while (_lines.length > maxLines) {
      _lines.removeFirst();
    }
  }

  Future<void> logAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    addLog('[INFO] App Version: ${info.version}+${info.buildNumber}');
  }
}
