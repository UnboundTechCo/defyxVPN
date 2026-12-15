import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A [WidgetRef] that reads from [container], for code under test that takes
/// a ref but only reads with it. Anything else it is asked fails the test.
class ContainerWidgetRef implements WidgetRef {
  ContainerWidgetRef(this._container);

  final ProviderContainer _container;

  @override
  T read<T>(ProviderListenable<T> provider) => _container.read(provider);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
