import 'package:defyx_vpn/features/home/application/home_ui_port.dart';
import 'package:defyx_vpn/features/notifications/application/notification_marks.dart';
import 'package:defyx_vpn/features/notifications/application/notifications_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows unseen notifications on the main screen, one at a time, once the
/// start-up dialogs are done. Each counts as seen once it was shown.
class NotificationPresenter {
  NotificationPresenter(this._ref);

  final WidgetRef _ref;
  bool _ready = false;
  bool _showing = false;

  /// From now on notifications may be shown; shows any waiting one.
  void start(BuildContext context) {
    _ready = true;
    present(context);
  }

  /// Shows the pending notifications, newest first, unless already showing.
  Future<void> present(BuildContext context) async {
    if (!_ready || _showing) return;
    _showing = true;
    try {
      while (context.mounted) {
        final next = await _ref.read(pendingNotificationProvider.future);
        if (next == null || !context.mounted) return;
        await _ref.read(notificationsSeenProvider.notifier).markSeen(next.id);
        if (!context.mounted) return;
        await _ref.read(homeUiPortProvider).showNotification(context, next);
      }
    } finally {
      _showing = false;
    }
  }
}
