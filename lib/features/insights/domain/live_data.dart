import 'package:defyx_vpn/features/insights/domain/traffic.dart';

/// What the apps sent and received lately, step by step.
class LiveData {
  const LiveData([this.steps = const []]);

  /// As often as the VPN core counts; a shorter step would find nothing new.
  static const Duration step = Duration(seconds: 5);
  static const int stepCount = 5;

  /// The time all steps cover.
  static final Duration covered = step * stepCount;

  /// Oldest first, at most [stepCount].
  final List<Traffic> steps;

  Traffic get total => steps.fold((
    up: 0,
    down: 0,
  ), (sum, s) => (up: sum.up + s.up, down: sum.down + s.down));

  LiveData add(Traffic traffic) {
    final all = [...steps, traffic];
    return LiveData(
      all.length > stepCount ? all.sublist(all.length - stepCount) : all,
    );
  }
}
