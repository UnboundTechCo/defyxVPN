import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_reader.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';

/// [pattern] with the method that worked on this network first, when the
/// flowline settings turn that on (R4); [pattern] unchanged otherwise.
Future<String> triedFirst(VpnContext vpn, String pattern) async {
  final flowline = await readSavedFlowlineSettings(
    vpn.read(secureStorageProvider),
  );
  if (flowline?.networkMemory != true) return pattern;
  final ordered = await vpn.networkMemory.order(pattern);
  if (ordered != pattern) {
    vpn.log.addLog('[INFO] Trying first what worked on this network');
  }
  return ordered;
}
