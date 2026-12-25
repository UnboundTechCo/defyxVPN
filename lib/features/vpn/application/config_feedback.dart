import 'dart:async';

import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

/// A feedback question on screen, which can be taken away.
abstract interface class FeedbackPrompt {
  void dismiss();
}

/// Puts the question on screen; [answer] gets true for Like, false for
/// Dislike, once the prompt is already gone.
typedef ShowFeedback =
    FeedbackPrompt Function(void Function(bool liked) answer);

/// Asks whether the configuration the VPN connected with works well:
/// [askAfter] after the connection is up and once no ad shows, once per
/// connection and configuration, while [enabled] (Diagnostics &
/// Experiments). The question goes away when the connection goes down or
/// the configuration changes before it was answered. An answer goes to
/// [record] in the background.
class ConfigFeedback {
  ConfigFeedback({
    required ShowFeedback show,
    required bool Function() enabled,
    required void Function(String method, bool liked) record,
    this.delay = askAfter,
  }) : _show = show,
       _enabled = enabled,
       _record = record;

  static const askAfter = Duration(seconds: 9);

  final ShowFeedback _show;
  final bool Function() _enabled;
  final void Function(String method, bool liked) _record;
  final Duration delay;

  Timer? _timer;
  FeedbackPrompt? _prompt;
  String? _method;
  bool _adShowing = false;

  /// [delay] is over, but an ad shows: the question comes when it is gone.
  bool _due = false;

  /// Whether an ad is on screen now.
  void updateAd({required bool showing}) {
    _adShowing = showing;
    if (_due) _ask();
  }

  /// The connection is now [status], over the configuration [method].
  void update(ConnectionStatus status, String method) {
    if (status != ConnectionStatus.connected) {
      _reset();
      _method = null;
      return;
    }
    if (method == _method) return;
    _reset();
    _method = method;
    _timer = Timer(delay, _ask);
  }

  void _ask() {
    _timer = null;
    _due = _adShowing;
    final method = _method;
    if (_due || method == null || !_enabled()) return;
    _prompt = _show((liked) {
      _prompt = null;
      _record(method, liked);
    });
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    _due = false;
    _prompt?.dismiss();
    _prompt = null;
  }

  void close() => _reset();
}
