import 'package:defyx_vpn/features/settings/application/stored_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the core checks the connection's quality by itself, which uses a
/// little data: "Automatic checks" in Settings › Health checks. Off by
/// default. It counts from the next connect.
class QualityChecksSetting extends StoredSwitch {
  QualityChecksSetting() : super('quality_checks_enabled', byDefault: false);
}

final qualityChecksSettingProvider =
    NotifierProvider<QualityChecksSetting, bool>(QualityChecksSetting.new);
