import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_clipboard.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('invalid or repeated mode fails parsing', () {
    expect(
      SplitTunnelSelectionClipboard.parse(
        '#mode\nexclusive\n#mode\ninclusive',
        'android',
      ),
      isNull,
    );
    expect(
      SplitTunnelSelectionClipboard.parse('#mode\ninvalid', 'android'),
      isNull,
    );
  });

  test('parses mode off', () {
    final selection = SplitTunnelSelectionClipboard.parse(
      '#mode\noff',
      'android',
    )!;

    expect(selection.mode, SplitTunnelMode.off);
  });

  test('empty mode fails and absent mode stays null', () {
    final empty = SplitTunnelSelectionClipboard.parse('#mode', 'android');
    final absent = SplitTunnelSelectionClipboard.parse(
      '#domain\nexample.com',
      'android',
    )!;

    expect(empty, isNull);
    expect(absent.mode, isNull);
  });

  test('mode with multiple items fails', () {
    expect(
      SplitTunnelSelectionClipboard.parse(
        '#mode\ninclusive\nexclusive',
        'android',
      ),
      isNull,
    );
  });
}
