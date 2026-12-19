import 'dart:async';

import 'package:defyx_vpn/features/connection_methods/application/flowline_loading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late FlowlineLoading loading;

  setUp(() {
    container = ProviderContainer();
    loading = container.read(flowlineLoadingProvider.notifier);
  });
  tearDown(() => container.dispose());

  bool isLoading() => container.read(flowlineLoadingProvider);

  test('off until a load runs', () {
    expect(isLoading(), isFalse);
  });

  test('on while a load runs, off when it ends', () async {
    final done = Completer<void>();
    final load = loading.track(() => done.future);
    expect(isLoading(), isTrue);

    done.complete();
    await load;
    expect(isLoading(), isFalse);
  });

  test('stays on until the last of overlapping loads ends', () async {
    final first = Completer<void>();
    final second = Completer<void>();
    final a = loading.track(() => first.future);
    final b = loading.track(() => second.future);

    first.complete();
    await a;
    expect(isLoading(), isTrue);

    second.complete();
    await b;
    expect(isLoading(), isFalse);
  });

  test('a failing load turns it off and rethrows', () async {
    await expectLater(
      loading.track<void>(() async => throw StateError('offline')),
      throwsStateError,
    );
    expect(isLoading(), isFalse);
  });
}
