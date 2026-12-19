/// The newest app log lines a ticket gets.
const ticketLogLines = 500;

final _rules = <(RegExp, String)>[
  // Config and other links: vless://…, https://…
  (RegExp(r'\b[a-z][a-z0-9+.-]*://\S+', caseSensitive: false), '[LINK]'),
  (RegExp(r'[\w.+-]+@[\w-]+(?:\.[\w-]+)+'), '[EMAIL]'),
  (
    RegExp(
      r'\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b',
      caseSensitive: false,
    ),
    '[ID]',
  ),
  (
    RegExp(
      r'\b(?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)\b',
    ),
    '[IP]',
  ),
  (
    RegExp(
      r'\b(?:[0-9a-f]{1,4}:){3,7}[0-9a-f]{1,4}\b|\b(?:[0-9a-f]{1,4}:){1,6}:[0-9a-f]{0,4}(?::[0-9a-f]{1,4}){0,5}',
      caseSensitive: false,
    ),
    '[IP]',
  ),
  // Host names: server.example.com (not versions or file names like app.dart).
  (
    RegExp(
      r'\b(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+(?:com|net|org|io|de|ir|me|xyz|info|app|dev|cloud|top|site|online|link|cc|co|uk|ru|cn)\b',
      caseSensitive: false,
    ),
    '[HOST]',
  ),
  // Keys, tokens and other long random strings.
  (RegExp(r'[A-Za-z0-9+/_=-]{24,}'), '[KEY]'),
];

/// App logs as a ticket may carry them: the newest [ticketLogLines] lines,
/// with links, emails, ids, IP addresses, host names and keys removed on the
/// device, before anything leaves it.
String cleanLogs(String raw, {int maxLines = ticketLogLines}) {
  final lines = raw.split('\n');
  final newest = lines.length > maxLines
      ? lines.sublist(lines.length - maxLines)
      : lines;
  var text = newest.join('\n');
  for (final (pattern, placeholder) in _rules) {
    text = text.replaceAll(pattern, placeholder);
  }
  return text.trim();
}
