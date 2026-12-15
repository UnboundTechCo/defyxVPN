import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:defyx_vpn/features/settings/application/settings_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(ref),
);

final settingsLoadingProvider = StateProvider<bool>((ref) => false);
