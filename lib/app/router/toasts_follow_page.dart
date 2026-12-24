import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Closes the toast when another page comes up: a toast speaks of the page
/// it came on. Follows the router's delegate, which also tells of a page
/// popped (the route information provider keeps that to itself), and counts
/// a page pushed over the shell, such as Premium, as one.
class ToastsFollowPage {
  ToastsFollowPage._(this._delegate) : _page = _topPage(_delegate);

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) => follow(ref.read(routerProvider));

  /// Follows [router]'s pages until the returned callback is called.
  static VoidCallback follow(GoRouter router) {
    final follower = ToastsFollowPage._(router.routerDelegate);
    router.routerDelegate.addListener(follower._changed);
    return () => router.routerDelegate.removeListener(follower._changed);
  }

  final GoRouterDelegate _delegate;
  String? _page;

  static String? _topPage(GoRouterDelegate delegate) =>
      delegate.currentConfiguration.isEmpty ? null : delegate.state.uri.path;

  void _changed() {
    final page = _topPage(_delegate);
    if (page == _page) return;
    _page = page;
    ToastUtil.closePageToast();
  }
}
