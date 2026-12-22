import 'package:defyx_vpn/core/logging/log_redactor.dart';

/// The newest app log lines a ticket gets.
const ticketLogLines = 500;

/// App logs as a ticket may carry them: the newest [ticketLogLines] lines,
/// with links, emails, ids, IP addresses, host names and keys removed on the
/// device, before anything leaves it ([redactLog]).
String cleanLogs(String raw, {int maxLines = ticketLogLines}) {
  final lines = raw.split('\n');
  final newest = lines.length > maxLines
      ? lines.sublist(lines.length - maxLines)
      : lines;
  return redactLog(newest.join('\n')).trim();
}
