import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/changed_only_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingStorage implements ISecureStorage {
  final values = <String, String>{};
  int writes = 0;

  @override
  Future<void> write(String key, String value) async {
    writes++;
    values[key] = value;
  }

  @override
  Future<void> writeMap(String key, Map<String, dynamic> map) =>
      write(key, jsonEncode(map));

  @override
  Future<Map<String, dynamic>> readMap(String key) async =>
      values[key] == null ? {} : jsonDecode(values[key]!);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  late _CountingStorage inner;
  late ChangedOnlyStorage storage;

  setUp(() {
    inner = _CountingStorage();
    storage = ChangedOnlyStorage(inner);
  });

  test('writes a new value', () async {
    await storage.write('k', 'a');
    expect(inner.values['k'], 'a');
    expect(inner.writes, 1);
  });

  test('skips a value it already holds', () async {
    await storage.write('k', 'a');
    await storage.write('k', 'a');
    expect(inner.writes, 1);
  });

  test('writes a changed value', () async {
    await storage.write('k', 'a');
    await storage.write('k', 'b');
    expect(inner.values['k'], 'b');
    expect(inner.writes, 2);
  });

  test('maps compare by their JSON', () async {
    await storage.writeMap('m', {'x': 1});
    await storage.writeMap('m', {'x': 1});
    expect(inner.writes, 1);
    expect(await storage.readMap('m'), {'x': 1});

    await storage.writeMap('m', {'x': 2});
    expect(inner.writes, 2);
  });
}
