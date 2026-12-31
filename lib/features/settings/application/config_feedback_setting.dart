import 'package:defyx_vpn/features/settings/application/stored_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the app asks for feedback on the configuration after a connect
/// (Diagnostics & Experiments). On by default.
class ConfigFeedbackSetting extends StoredSwitch {
  ConfigFeedbackSetting() : super('config_feedback_enabled', byDefault: true);
}

final configFeedbackSettingProvider =
    NotifierProvider<ConfigFeedbackSetting, bool>(ConfigFeedbackSetting.new);
