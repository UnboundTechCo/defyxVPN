import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// The page on top of a [GoRouter], as a URI string ("/main", ...), after
/// go, push and pop alike. Follows the router's delegate, which also tells
/// of a page popped (the route information provider keeps that to itself),
/// and counts a page pushed over the shell, such as Premium, as the top one.
class TopPage extends ChangeNotifier {
  TopPage(this._router) : _location = _locationOf(_router) {
    _router.routerDelegate.addListener(_changed);
  }

  final GoRouter _router;
  String _location;
  bool _scheduled = false;
  bool _disposed = false;

  /// The page shown; before the router builds its first, the one it will.
  String get location => _location;

  static String _locationOf(GoRouter router) =>
      router.routerDelegate.topPage?.toString() ??
      router.routeInformationProvider.value.uri.toString();

  // The delegate also tells while the Router builds (its first page, a
  // redirect), when providers following this may not change: so a microtask
  // later, once the build is over.
  void _changed() {
    if (_scheduled) return;
    _scheduled = true;
    scheduleMicrotask(_update);
  }

  void _update() {
    _scheduled = false;
    if (_disposed) return;
    final location = _locationOf(_router);
    if (location == _location) return;
    _location = location;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _router.routerDelegate.removeListener(_changed);
    super.dispose();
  }
}

/// The page on top of the delegate's stack.
extension TopPageOf on GoRouterDelegate {
  /// Its location; null before the router builds its first page.
  ///
  /// The top state's, not the match list's: after a push the list keeps the
  /// location it was pushed over.
  Uri? get topPage => currentConfiguration.isEmpty ? null : state.uri;
}
