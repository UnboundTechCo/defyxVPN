import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:flutter/widgets.dart';

/// The timing every Premium animation shares. They only move things into
/// the places they already have: at rest each page looks exactly as without
/// them.
abstract final class PremiumMotion {
  /// A page, a tab or a step changing.
  static const page = Duration(milliseconds: 280);

  /// Something chosen: a plan, a device count, a tab.
  static const select = Duration(milliseconds: 200);

  /// Something arriving when its page opens. With [stagger], a page of ten
  /// arrivals has settled within half a second.
  static const enter = Duration(milliseconds: 300);

  /// Between one arrival and the next.
  static const stagger = Duration(milliseconds: 20);

  static const curve = Curves.easeOutCubic;

  /// [duration], or none when the system asks for less motion or the battery
  /// is low.
  static Duration of(BuildContext context, Duration duration) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return still ? Duration.zero : AnimationService().adjustDuration(duration);
  }
}
