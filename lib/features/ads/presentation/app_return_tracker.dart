import 'package:flutter/widgets.dart';

/// Tells the user coming back to the app (after it was in the background:
/// hidden or paused) from brief interruptions that only make it inactive
/// (the notification shade, Control Center, a system dialog such as the VPN
/// permission). A return made on another page counts once the main screen
/// is in view again.
class AppReturnTracker {
  bool _pending = false;

  void onLifecycleChange(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _pending = true;
    }
  }

  /// Whether the user is back, now; each return counts once.
  bool takeReturn({required bool foreground, required bool onScreen}) {
    if (!_pending || !foreground || !onScreen) return false;
    _pending = false;
    return true;
  }
}
