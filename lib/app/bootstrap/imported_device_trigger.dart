import 'dart:async';

import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/imported_device_report.dart';
import 'package:defyx_vpn/features/premium/domain/imported_device_answer.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts this device for its imported configs (ImportedDeviceReport) on each
/// connect, and says why when one had to go. Only while connected, so it
/// leaves through the tunnel.
class ImportedDeviceTrigger {
  ImportedDeviceTrigger._();

  static final _methodInUse = Provider<String?>((ref) {
    final status = ref.watch(connectionStateProvider.select((s) => s.status));
    final method = ref.watch(groupStateProvider.select((g) => g.groupName));
    return status == ConnectionStatus.connected && method.isNotEmpty
        ? method
        : null;
  });

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) {
    ref.listenManual(_methodInUse, (_, method) {
      if (method != null) unawaited(_report(ref, method));
    }, fireImmediately: true);
  }

  static Future<void> _report(WidgetRef ref, String method) async {
    try {
      final answers = await ref.read(importedDeviceReportProvider).send(method);
      if (!ref.context.mounted) return;
      final l10n = lookupAppLocalizations(
        ref.read(languageProvider).language.locale,
      );
      final reasons = {
        for (final answer in answers)
          ?switch (answer) {
            DeviceLimitReached() => l10n.importedConfigsDeviceLimit,
            DeviceRemoved() => l10n.importedConfigsDeviceRemoved,
            DeviceCounted() => null,
          },
      };
      reasons.forEach(ToastUtil.showToast);
    } catch (e) {
      AppLog.error('Imported device report failed: $e');
    }
  }
}
