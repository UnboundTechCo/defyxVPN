import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'golden_comparator.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final base = goldenFileComparator;
  if (base is LocalFileComparator) {
    goldenFileComparator = GoldenComparator(
      base.basedir.resolve('golden_test.dart'),
    );
  }
  await testMain();
}
