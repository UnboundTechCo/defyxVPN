import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/connection_methods/application/account_methods_filter.dart';
import 'package:defyx_vpn/features/connection_methods/application/imported_methods.dart';

/// Decides which account methods (premium, market, rewards) the saved methods
/// hold: those of the signed-in account, and those from files the user
/// imported, which work signed out too.
class AccountMethodsPolicy {
  const AccountMethodsPolicy(this._storage);

  final ISecureStorage _storage;

  /// What to save when [loaded] arrives: [fetched] just now from the server,
  /// or else from the core's cache or a file, neither of which knows what the
  /// account has now, so its methods stay as saved. [added] are the configs of
  /// a file the user just imported.
  Future<List<dynamic>> methodsToSave(
    List<dynamic> loaded, {
    required bool fetched,
    List<Map<String, dynamic>> added = const [],
  }) async {
    final saved = await _saved();
    final List<dynamic> methods;
    if (!await _signedIn()) {
      methods = withoutAccountMethods(loaded);
    } else if (fetched || saved == null) {
      methods = loaded;
    } else {
      methods = [
        ...accountMethodsOf(withoutImportedMethods(saved)),
        ...withoutAccountMethods(loaded),
      ];
    }
    return withImportedMethods(
      methods,
      withNewImports(importedMethodsOf(saved ?? const []), added),
      DateTime.now(),
    );
  }

  /// The saved methods once nobody is signed in any more, or null when
  /// nothing changes.
  Future<List<dynamic>?> signedOutMethods() async {
    final saved = await _saved();
    if (saved == null || await _signedIn()) return null;
    final kept = [
      for (final method in saved)
        if (isImportedMethod(method) ||
            withoutAccountMethods([method]).isNotEmpty)
          method,
    ];
    return kept.length == saved.length ? null : kept;
  }

  /// The saved methods without those from imported files, or null when none
  /// are saved.
  Future<List<dynamic>?> methodsWithoutImports() async {
    final saved = await _saved();
    return saved == null ? null : withoutImportedMethods(saved);
  }

  /// Reads the token as it is: asking for a fresh one can sign out, and
  /// signing out waits for the save this is a part of.
  Future<bool> _signedIn() async =>
      (await _storage.read(premiumTokenKey) ?? '').isNotEmpty;

  Future<List<dynamic>?> _saved() async {
    final saved = await _storage.read(flowLineKey);
    if (saved == null || saved.isEmpty) return null;
    try {
      final methods = json.decode(saved);
      return methods is List ? methods : null;
    } on FormatException {
      return null;
    }
  }
}
