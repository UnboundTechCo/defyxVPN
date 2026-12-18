import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ids of the notifications already shown, kept on the device only.
final notificationsSeenProvider =
    AsyncNotifierProvider<NotificationsSeenNotifier, Set<String>>(
      NotificationsSeenNotifier.new,
    );

class NotificationsSeenNotifier extends AsyncNotifier<Set<String>> {
  /// Ids kept; the oldest go first. Expired notifications leave the feed,
  /// so their ids are not needed for long.
  static const maxIds = 100;

  @override
  Future<Set<String>> build() async {
    try {
      final raw = await ref
          .read(secureStorageProvider)
          .read(notificationsSeenKey);
      final ids = raw == null ? null : json.decode(raw);
      return ids is List ? ids.whereType<String>().toSet() : <String>{};
    } catch (e) {
      AppLog.error('Could not read seen notifications: $e');
      return <String>{};
    }
  }

  Future<void> markSeen(String id) async {
    final current = await future;
    if (current.contains(id)) return;
    final next = keepNewest({...current, id}, maxIds);
    state = AsyncData(next);
    try {
      await ref
          .read(secureStorageProvider)
          .write(notificationsSeenKey, json.encode(next.toList()));
    } catch (e) {
      AppLog.error('Could not save seen notifications: $e');
    }
  }
}

/// The last [max] of [ids], in the order they were added.
Set<String> keepNewest(Set<String> ids, int max) =>
    ids.length > max ? ids.skip(ids.length - max).toSet() : ids;
