/// A reportable source location. Exception text, arguments, URLs and full
/// paths are deliberately excluded from the upload.
class CrashFrame {
  const CrashFrame(this.symbol, this.file, this.line);

  final String symbol;
  final String file;
  final int line;

  static final _frame = RegExp(r'^#\d+\s+(\S+) \((.+)\)$');
  static final _location = RegExp(r'^(.+?):(\d+)(?::\d+)?$');
  static final _symbol = RegExp(
    r'^[A-Za-z_$<][A-Za-z0-9_.$<>*()\[\]-]{0,119}$',
  );
  static final _file = RegExp(
    r'^[A-Za-z0-9_-][A-Za-z0-9_.-]{0,100}\.(?:dart|go|cpp|cc|c|h)$',
  );

  static List<CrashFrame> fromStack(StackTrace? trace) {
    final frames = <CrashFrame>[];
    for (final line in (trace?.toString() ?? '').split('\n')) {
      final match = _frame.firstMatch(line.trimRight());
      if (match == null) continue;
      final symbol = match[1]!;
      final location = _location.firstMatch(match[2]!);
      if (!_symbol.hasMatch(symbol) || location == null) continue;
      final path = location[1]!;
      if (path.contains('://') && !path.startsWith('file:///')) continue;
      final file = path.split(RegExp(r'[/\\]')).last;
      final lineNumber = int.tryParse(location[2]!) ?? 0;
      if (!_file.hasMatch(file) || lineNumber < 1 || lineNumber > 1000000) {
        continue;
      }
      frames.add(CrashFrame(symbol, file, lineNumber));
      if (frames.length == 32) break;
    }
    return frames;
  }

  static StackTrace sanitizedStack(StackTrace? trace) => StackTrace.fromString(
    fromStack(trace).indexed
        .map((entry) {
          final (index, frame) = entry;
          return '#$index      ${frame.symbol} (${frame.file}:${frame.line})';
        })
        .join('\n'),
  );

  static CrashFrame? fromJson(Object? value) {
    if (value is! Map) return null;
    final symbol = value['symbol'];
    final file = value['file'];
    final line = value['line'];
    if (symbol is! String ||
        !_symbol.hasMatch(symbol) ||
        file is! String ||
        !_file.hasMatch(file) ||
        line is! int ||
        line < 1 ||
        line > 1000000) {
      return null;
    }
    return CrashFrame(symbol, file, line);
  }

  Map<String, Object> toJson() => {
    'symbol': symbol,
    'file': file,
    'line': line,
  };
}
