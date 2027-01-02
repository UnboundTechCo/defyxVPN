import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/changed_only_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/features/connection_methods/application/account_methods_filter.dart';
import 'package:defyx_vpn/features/connection_methods/application/account_methods_policy.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_saver.dart';

/// The flowline in secure storage: every change to it goes through here, one
/// after the other, as each starts from the methods the one before saved.
class SavedFlowline {
  SavedFlowline(
    ISecureStorage storage, {
    required void Function() onSettingsSaved,
    required Future<void> Function() onMethodsSaved,
  }) : _policy = AccountMethodsPolicy(storage),
       _saver = FlowlineSaver(
         ChangedOnlyStorage(storage),
         onSettingsSaved: onSettingsSaved,
       ),
       _onMethodsSaved = onMethodsSaved;

  final AccountMethodsPolicy _policy;
  final FlowlineSaver _saver;
  final Future<void> Function() _onMethodsSaved;
  Future<void> _last = Future.value();

  /// Saves the payload [flowLine]: [fetched] just now from the server, or
  /// else from the core's cache or, with [isImport], a file the user picked.
  /// Returns the methods in it, or null when it can't be saved.
  Future<List<dynamic>?> save(
    String flowLine, {
    required bool fetched,
    bool isImport = false,
  }) => _inTurn('saveFlowline', () async {
    final decoded = json.decode(flowLine);

    // A structurally-empty/placeholder blob (e.g. "{}") must never overwrite
    // previously-saved good data (would corrupt flowLineKey with "null").
    final methods = decoded is Map ? decoded['flowLine'] : null;
    if (methods is! List) {
      AppLog.warning('Flowline payload has no flowLine data, skipping save');
      return null;
    }

    await _saver.savePayload(decoded as Map);
    await _saveMethods(
      await _policy.methodsToSave(
        methods,
        fetched: fetched,
        added: isImport ? accountMethodsOf(methods) : const [],
      ),
    );
    return methods;
  });

  /// Removes the methods of the account nobody is signed in to any more.
  Future<void> dropAccountMethods() => _inTurn('dropAccountMethods', () async {
    final kept = await _policy.signedOutMethods();
    if (kept != null) await _saveMethods(kept);
  });

  /// Saves the methods as [change] makes them, if that changes any; [name] is
  /// for the log.
  Future<void> change(
    String name,
    List<dynamic> Function(List<dynamic> saved) change,
  ) => _inTurn(name, () async {
    final saved = await _policy.savedMethods();
    if (saved == null) return;
    final changed = change(saved);
    if (json.encode(changed) != json.encode(saved)) await _saveMethods(changed);
  });

  Future<List<dynamic>> methods() async =>
      await _inTurn('methods', _policy.savedMethods) ?? const [];

  Future<void> _saveMethods(List<dynamic> methods) async {
    await _saver.saveMethods(methods);
    await _onMethodsSaved();
  }

  /// Runs [change] after the ones before it. One that fails, such as on a
  /// cached flowline of an incompatible older or newer schema, is skipped
  /// rather than crashing the start, and gives null.
  Future<T?> _inTurn<T>(String name, Future<T?> Function() change) {
    final turn = _last.then((_) async {
      try {
        return await change();
      } catch (e, stack) {
        AppLog.error('Flowline: $name failed: $e');
        await DesktopErrorLogger().logError('FlowlineService.$name', e, stack);
        return null;
      }
    });
    _last = turn;
    return turn;
  }
}
