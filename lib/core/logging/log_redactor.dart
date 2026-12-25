/// Removes from log text what could point to a person, their network or a
/// server, so the log can be shown, copied and shared as it is.
final _rules = <(RegExp, String)>[
  // The account name in home folders: /Users/<name>, /home/<name>,
  // C:\Users\<name> (Windows names may have spaces). First, so the key rule
  // doesn't swallow the whole path.
  (
    RegExp(r'(?<=(?:/Users|/home)/)[^/\\\s"]+|(?<=\\Users\\)[^\\"\n]+'),
    '[USER]',
  ),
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
  // Reverse lookups name an address backwards: 0.178.168.192.in-addr.arpa.
  (RegExp(r'[\w.-]*\.(?:in-addr|ip6)\.arpa\b', caseSensitive: false), '[HOST]'),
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

/// [text] with home folder names, links, emails, ids, IP addresses, host
/// names and keys replaced by placeholders. Running it twice changes nothing.
String redactLog(String text) {
  var redacted = text;
  for (final (pattern, placeholder) in _rules) {
    redacted = redacted.replaceAll(pattern, placeholder);
  }
  return redacted;
}
