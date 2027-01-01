import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether any connection method came from a file the user imported.
final hasImportedMethodsProvider = Provider<bool>((ref) {
  final group = ref.watch(
    settingsProvider.select(
      (settings) => settings.groups[SettingsGroupId.connectionMethod],
    ),
  );
  return group?.items.any((item) => item.isImported) ?? false;
});
