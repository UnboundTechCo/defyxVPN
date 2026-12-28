import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The modal barriers over the app's column on desktop: those of the
/// dialogs and sheets open in it, which dim the space beside the column
/// with it.
final columnBarriersProvider = Provider<ColumnBarriers>((ref) {
  final barriers = ColumnBarriers();
  ref.onDispose(barriers.dispose);
  return barriers;
});

/// The routes whose barrier shows over the app: from when they are pushed
/// until their barrier has faded out, bottom to top.
class ColumnBarriers extends ChangeNotifier {
  final List<ModalRoute<Object?>> _routes = [];

  List<ModalRoute<Object?>> get routes => List.unmodifiable(_routes);

  /// Watches the routes of one navigator; each navigator needs its own.
  NavigatorObserver observer() => _BarrierObserver(this);

  void _pushed(Route<Object?> route) {
    if (route is! ModalRoute<Object?>) return;
    final animation = route.animation;
    if (animation == null || (route.barrierColor?.a ?? 0) == 0) return;
    void fadedOut(AnimationStatus status) {
      if (status != AnimationStatus.dismissed) return;
      animation.removeStatusListener(fadedOut);
      _removed(route);
    }

    animation.addStatusListener(fadedOut);
    _routes.add(route);
    notifyListeners();
  }

  void _removed(Route<Object?>? route) {
    if (_routes.remove(route)) notifyListeners();
  }
}

/// A popped route keeps its barrier while it fades out; one removed
/// without a transition loses it at once.
class _BarrierObserver extends NavigatorObserver {
  _BarrierObserver(this._barriers);

  final ColumnBarriers _barriers;

  @override
  void didPush(Route<Object?> route, Route<Object?>? previousRoute) =>
      _barriers._pushed(route);

  @override
  void didRemove(Route<Object?> route, Route<Object?>? previousRoute) =>
      _barriers._removed(route);

  @override
  void didReplace({Route<Object?>? newRoute, Route<Object?>? oldRoute}) {
    _barriers._removed(oldRoute);
    if (newRoute != null) _barriers._pushed(newRoute);
  }
}

/// [route]'s barrier as the route draws it over the column: its colour,
/// faded in and out with the route's animation along its barrier curve.
class ColumnBarrierShade extends StatelessWidget {
  const ColumnBarrierShade({super.key, required this.route});

  final ModalRoute<Object?> route;

  @override
  Widget build(BuildContext context) {
    final color = ColorTween(
      begin: route.barrierColor!.withValues(alpha: 0),
      end: route.barrierColor,
    ).chain(CurveTween(curve: route.barrierCurve));
    return AnimatedBuilder(
      animation: route.animation!,
      builder: (context, _) =>
          ColoredBox(color: color.evaluate(route.animation!)!),
    );
  }
}
