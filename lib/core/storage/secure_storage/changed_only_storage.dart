import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';

/// Writes to [_storage] only what differs from what it already holds.
///
/// A write to secure storage can take seconds when it holds large values
/// (Android rewrites and re-encrypts its whole file), while reading one value
/// is quick. Saving the same flowline again, as every start does from the
/// cache, then costs a few reads instead of several writes.
final class ChangedOnlyStorage implements ISecureStorage {
  const ChangedOnlyStorage(this._storage);

  final ISecureStorage _storage;

  @override
  Future<void> write(String key, String value) async {
    if (await _storage.read(key) == value) return;
    await _storage.write(key, value);
  }

  @override
  Future<void> writeMap(String key, Map<String, dynamic> map) =>
      write(key, jsonEncode(map));

  @override
  Future<Map<String, dynamic>> readMap(String key) => _storage.readMap(key);

  @override
  Future<String?> read(String key) => _storage.read(key);

  @override
  Future<void> delete(String key) => _storage.delete(key);
}
