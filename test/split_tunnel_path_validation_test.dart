import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_path_validation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Windows paths are validated without checking existence', () {
    expect(isValidWindowsPath('C:/missing/example.exe'), isTrue);
    expect(isValidWindowsPath('C:/bad?name.exe'), isFalse);
  });

  test('Linux paths are validated without checking existence', () {
    expect(isValidLinuxPath('/missing/example'), isTrue);
    expect(isValidLinuxPath('bad\u0000path'), isFalse);
  });
}
