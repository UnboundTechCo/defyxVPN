import 'dart:convert';

import 'package:defyx_vpn/core/data/local/secure_storage/secure_storage_interface.dart';

/// In-memory [ISecureStorage]. [values] is the stored state, open for tests
/// to seed and inspect. Set [failWrites] to make every write throw, as the
/// Android keystore sometimes does.
class FakeSecureStorage implements ISecureStorage {
  final Map<String, String> values = {};
  bool failWrites = false;

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('write failed');
    values[key] = value;
  }

  @override
  Future<void> writeMap(String key, Map<String, dynamic> map) =>
      write(key, jsonEncode(map));

  @override
  Future<Map<String, dynamic>> readMap(String key) async =>
      jsonDecode(values[key] ?? '{}') as Map<String, dynamic>;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> delete(String key) async => values.remove(key);
}
