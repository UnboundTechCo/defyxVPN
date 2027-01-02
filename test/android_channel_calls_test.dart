// Each call of VpnBridge has to reach its answer on Android. One that doesn't
// fails silently: the app then takes the platform for one that can't do it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _bridge = 'lib/features/vpn/data/bridge';
const _android = 'android/app/src/main/kotlin/com/defyx/defyx';

void main() {
  test('Android answers every call but the desktop ones', () {
    expect(_calls().difference(_answered()), {
      'clearVpnCache',
      'networkChanged',
      'startupDone',
      'updateTrayState',
      'verifyGateway',
    });
  });
}

/// The methods the bridge calls.
Set<String> _calls() {
  final call = RegExp(r"""(?:invokeMethod(?:<.+?>)?|_runs)\(\s*'(\w+)'""");
  return {
    for (final file in Directory(_bridge).listSync().whereType<File>())
      for (final match in call.allMatches(file.readAsStringSync())) match[1]!,
  };
}

/// The methods MainActivity answers itself, and those of CoreQueries if it
/// passes on what it doesn't know.
Set<String> _answered() {
  final activity = File('$_android/MainActivity.kt').readAsStringSync();
  return {
    ..._cases(activity),
    if (activity.contains('else -> CoreQueries.take('))
      ..._cases(File('$_android/CoreQueries.kt').readAsStringSync()),
  };
}

/// The names in front of each `->` of a Kotlin `when`.
Set<String> _cases(String source) => {
  for (final line in RegExp(
    r'^ +((?:"\w+"(?:, )?)+) ->',
    multiLine: true,
  ).allMatches(source))
    for (final name in RegExp(r'\w+').allMatches(line[1]!)) name[0]!,
};
