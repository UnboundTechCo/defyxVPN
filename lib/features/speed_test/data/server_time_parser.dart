/// Reads the server's own processing time from Cloudflare's `server-timing`
/// header, which download times leave out (as Cloudflare's engine does).
abstract final class ServerTimeParser {
  static final _requestDuration = RegExp(
    r'(?:^|,\s*)cfReq(?:uest)?Dur(?:ation)?;\s*dur=([0-9.]+)',
    caseSensitive: false,
  );
  static final _speedDuration = RegExp(
    r'cfSpeed[a-zA-Z]*;\s*dur=([0-9.]+)',
    caseSensitive: false,
  );

  /// Server processing time from Cloudflare's `server-timing` header.
  static Duration parse(String? header) {
    if (header == null || header.isEmpty) return Duration.zero;
    const minMs = 0.01;

    var ms =
        double.tryParse(_requestDuration.firstMatch(header)?.group(1) ?? '') ??
        0;
    if (ms <= minMs) {
      ms = _speedDuration
          .allMatches(header)
          .map((m) => double.tryParse(m.group(1)!) ?? 0)
          .fold(0.0, (sum, value) => sum + value);
    }
    if (ms <= minMs) return Duration.zero;
    return Duration(microseconds: (ms * 1000).round());
  }
}
