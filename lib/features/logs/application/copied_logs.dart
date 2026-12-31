import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:intl/intl.dart';

/// The most characters of the log that are copied: its newest. A device has
/// little room for copied text, Android less than 1 MB.
const copiedLogLength = 150 * 1024;

/// The most characters of each crash that are copied: its first, which say
/// what went wrong.
const copiedCrashLength = 16 * 1024;

/// The most crashes that are copied along with the log.
const crashesCopiedWithLog = 3;

/// When a crash happened, in the device's time.
String crashTime(DateTime at) => DateFormat('yyyy-MM-dd HH:mm').format(at);

/// The [log] and the newest of the [crashes], each under its [title], as one
/// text to paste for support. It ends with what was left out, if anything.
String copiedLogsText({
  String log = '',
  List<CrashLog> crashes = const [],
  int mostCrashes = CrashLogArchive.keptCrashes,
  required String Function(CrashLogKind kind) title,
}) {
  final newestLines = _end(log, copiedLogLength);
  final copied = crashes.take(mostCrashes).toList();
  final starts = [
    for (final crash in copied) _start(crash.text, copiedCrashLength),
  ];
  var cutFromCrashes = 0;
  for (final (index, crash) in copied.indexed) {
    cutFromCrashes += crash.text.length - starts[index].length;
  }
  final leftOut = [
    if (newestLines.length < log.length)
      '${_kilobytes(log.length - newestLines.length)} of older lines',
    if (cutFromCrashes > 0)
      '${_kilobytes(cutFromCrashes)} from the end of the crashes above',
    if (copied.length < crashes.length)
      'older crashes: ${crashes.length - copied.length}',
  ];
  return [
    if (newestLines.isNotEmpty) newestLines,
    for (final (index, crash) in copied.indexed)
      '${title(crash.kind)} · ${crashTime(crash.at)}\n${starts[index]}',
    if (leftOut.isNotEmpty) '[Left out: ${leftOut.join(', ')}]',
  ].join('\n\n');
}

/// The last lines of [text] that fit in [length] characters.
String _end(String text, int length) {
  if (text.length <= length) return text;
  final cut = text.length - length;
  final lineEnd = text.indexOf('\n', cut - 1);
  return text.substring(lineEnd < 0 ? cut : lineEnd + 1);
}

/// The first lines of [text] that fit in [length] characters.
String _start(String text, int length) {
  if (text.length <= length) return text;
  final lineEnd = text.lastIndexOf('\n', length);
  return text.substring(0, lineEnd <= 0 ? length : lineEnd);
}

String _kilobytes(int characters) => '${(characters / 1024).ceil()} KB';
