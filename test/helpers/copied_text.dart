import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the test copies to the clipboard from here on.
List<String> copiedTexts(WidgetTester tester) {
  final messenger = tester.binding.defaultBinaryMessenger;
  final copied = <String>[];
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      copied.add((call.arguments as Map)['text'] as String);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return copied;
}
