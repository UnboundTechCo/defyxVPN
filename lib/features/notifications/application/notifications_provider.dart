import 'dart:convert';

import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/notifications/application/notification_marks.dart';
import 'package:defyx_vpn/features/notifications/domain/app_notification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The notifications saved from the last flowline, in the app's language.
/// Read again whenever a new flowline is saved.
final appNotificationsProvider = FutureProvider<List<AppNotification>>((
  ref,
) async {
  ref.watch(flowlineSettingsRevisionProvider);
  final language = ref.watch(languageProvider).language.code;
  try {
    final raw = await ref.read(secureStorageProvider).read(apiNotificationsKey);
    if (raw == null || raw.isEmpty) return const [];
    return AppNotification.listFrom(json.decode(raw), language);
  } catch (e) {
    AppLog.error('Could not read notifications: $e');
    return const [];
  }
});

/// The next notification to show: the newest live one not shown yet.
final pendingNotificationProvider = FutureProvider<AppNotification?>((
  ref,
) async {
  final notifications = await ref.watch(appNotificationsProvider.future);
  final seen = await ref.watch(notificationsSeenProvider.future);
  return nextNotification(notifications, seen, DateTime.now());
});

/// The newest of [notifications] that is live at [now] and not in [seen].
AppNotification? nextNotification(
  List<AppNotification> notifications,
  Set<String> seen,
  DateTime now,
) {
  AppNotification? next;
  for (final n in notifications) {
    if (!n.isLiveAt(now) || seen.contains(n.id)) continue;
    if (next == null || n.sentAt.isAfter(next.sentAt)) next = n;
  }
  return next;
}
