import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_import.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:file_picker/file_picker.dart';

/// No config file comes near this. Android shows every file, and the whole
/// of a film would not fit into memory.
const _maxBytes = 16 * 1024 * 1024;

/// Lets the user pick a `.dfx` config file, adds its configs to the methods
/// and says how it went. Takes no context: the menu that asks is closed by
/// the time the picker returns.
Future<void> importConfigFile(
  IFlowlineService flowline,
  AppLocalizations l10n,
) async {
  final outcome = await _pickAndImport(flowline);
  if (outcome == null) return;
  ToastUtil.showToast(switch (outcome) {
    FlowlineImport.configs => l10n.configImportDone,
    FlowlineImport.noConfigs => l10n.configImportEmpty,
    FlowlineImport.unreadable => l10n.configImportFailed,
  });
  if (outcome == FlowlineImport.unreadable) return;
  // The file's built-in methods can be older than the server's.
  await flowline.saveFlowline(offlineMode: false, forceUpdate: true);
}

/// Null when the user picks nothing.
Future<FlowlineImport?> _pickAndImport(IFlowlineService flowline) async {
  try {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['dfx'],
    );
    if (file == null) return null;
    if ((await file.length() ?? 0) > _maxBytes) {
      return FlowlineImport.unreadable;
    }
    return await flowline.importFile(utf8.decode(await file.readAsBytes()));
  } catch (e) {
    // Such as a picture, which is no text.
    AppLog.error('Failed to import a config file: $e');
    return FlowlineImport.unreadable;
  }
}
