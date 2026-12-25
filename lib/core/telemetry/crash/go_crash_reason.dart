/// What a fatal error was, from the functions it was thrown in, culprit
/// first. Go prints `fatal error: …` before it starts copying its output to
/// the crash file (debug.SetCrashOutput), so that line never gets there: the
/// file begins at "runtime stack:", or at the crashing goroutine. The
/// function that called throw() tells most reasons apart.
String goFatalReason(List<String> functions) {
  // One throw can take several of these, e.g. runtime.fatal called by
  // internal/runtime/maps.fatal.
  var thrown = functions.indexWhere(_throws.contains);
  if (thrown < 0) return 'Go fatal error';
  while (thrown + 1 < functions.length &&
      _throws.contains(functions[thrown + 1])) {
    thrown++;
  }
  if (thrown + 1 >= functions.length) return 'Go fatal error';
  final thrower = functions[thrown + 1];
  final reason = functions[thrown] == 'internal/runtime/maps.fatal'
      ? 'concurrent map access'
      : _reasons[thrower];
  return reason == null
      ? 'fatal error in $thrower'
      : 'fatal error in $thrower: $reason';
}

/// A crash's [summary] as a report may carry it: only the Go runtime's own
/// words, which hold types, numbers and function names. The text of any
/// other panic comes from a library and can quote an address or a config,
/// so it stays on the device.
String reportedGoReason(String summary) => _runtimeWords.hasMatch(summary)
    ? summary
    : summary.startsWith('panic: ')
    ? 'panic'
    : 'no reason given';

// Only the runtime itself writes "fatal error" and the signal line; a panic
// starts with "panic: " and then has the text its caller gave it.
final _runtimeWords = RegExp(
  r'^(?:fatal error[ :].{1,160}'
  r'|SIG[A-Z0-9]+: [\w ,/-]{1,60}'
  r'|panic: (?:runtime error: .{1,160}'
  r'|interface conversion: .{1,160}'
  r'|assignment to entry in nil map'
  r'|send on closed channel'
  r'|close of (?:nil|closed) channel)'
  r'(?: \[recovered(?:, repanicked)?\])?)$',
);

const _throws = {
  'runtime.throw',
  'runtime.fatal',
  'internal/runtime/maps.fatal',
  'sync.fatal',
  'sync.throw',
  'internal/sync.fatal',
  'internal/sync.throw',
};

// The callers of throw() that have one reason (Go 1.27, Android and iOS).
const _reasons = {
  'runtime.newstack': 'stack overflow',
  'runtime.badmorestackg0.func1': 'system stack overflow',
  'runtime.(*mcache).refill': 'out of memory',
  'runtime.(*mcache).allocLarge': 'out of memory',
  'runtime.stackalloc': 'out of memory',
  'runtime.stackpoolalloc': 'out of memory',
  'runtime.getempty': 'out of memory',
  'runtime.rawruneslice': 'out of memory',
  'runtime.persistentalloc1': 'out of memory',
  'runtime.recordspan': 'out of memory',
  'runtime.newArenaMayUnlock': 'out of memory',
  'runtime.newosproc': 'failed to create a new OS thread',
  'runtime.checkmcount': 'too many OS threads',
  'runtime.sigpanic': 'unexpected signal during runtime execution',
};
