import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_clipboard.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_import.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SplitTunnelSelectionImport parseSelection(String text, String os) =>
      SplitTunnelSelectionClipboard.parse(text, os)!;

  test('exports tagged selection', () {
    final text = SplitTunnelSelectionClipboard.exportSelection(
      SplitTunnelMode.excludeSelected,
      [
        const SplitTunnelRule(
          type: SplitTunnelRuleType.domain,
          value: 'example.com',
        ),
      ],
      ['com.example.one', 'com.example.two'],
      'android',
    );

    expect(
      text,
      '#mode\nexclusive\n#domain\nexample.com\n'
      '#geoip\n'
      '#android\ncom.example.one\ncom.example.two',
    );
  });

  test('exports off mode', () {
    final text = SplitTunnelSelectionClipboard.exportSelection(
      SplitTunnelMode.off,
      const [],
      ['com.example.one', 'com.example.two'],
      'android',
    );

    expect(
      text,
      '#domain\n#geoip\n'
      '#android\ncom.example.one\ncom.example.two',
    );
  });

  test('exports every generic and current OS tag when empty', () {
    final text = SplitTunnelSelectionClipboard.exportSelection(
      SplitTunnelMode.off,
      const [],
      const [],
      'android',
    );

    expect(text, '#domain\n#geoip\n#android');
  });

  test('imports compatible boolean header and package names', () {
    final selection = SplitTunnelSelectionClipboard.parseLegacy(
      'true\ncom.example.one\ncom.example.two',
    )!;

    expect(selection.apps, ['com.example.one', 'com.example.two']);
    expect(selection.mode, SplitTunnelMode.excludeSelected);
  });

  test('imports plain newline or comma-separated lists', () {
    expect(
      SplitTunnelSelectionClipboard.parseLegacy(
        'com.example.one\ncom.example.two',
      )!.apps,
      ['com.example.one', 'com.example.two'],
    );
    expect(
      SplitTunnelSelectionClipboard.parseLegacy(
        'com.example.one,com.example.two',
      )!.apps,
      ['com.example.one', 'com.example.two'],
    );
    expect(
      SplitTunnelSelectionClipboard.parseLegacy(
        'com.example.one\ncom.example.two',
      )!.mode,
      isNull,
    );
  });

  test('filters non-package lines', () {
    final selection = SplitTunnelSelectionClipboard.parseLegacy(
      'true\ncom.example.one\nnot a package\ncom.example.two',
    )!;

    expect(selection.apps, ['com.example.one', 'com.example.two']);
  });

  test('invalid-only legacy input fails parsing', () {
    expect(SplitTunnelSelectionClipboard.parseLegacy('invalid'), isNull);
    expect(
      SplitTunnelSelectionClipboard.parseLegacy('true\ninvalid\nnot a package'),
      isNull,
    );
  });

  test('parses tagged rules, repeated tags and unsupported tags', () {
    final selection = parseSelection(
      '#windows\nC:/ignored\n'
          '#domain\nexample.com\n'
          '#unknown\nignored.example\n'
          '#domain\nsecond.example\n'
          '#geoip\nir\n'
          '#android\ncom.example.one\n'
          '#android\ncom.example.two\n'
          '#mode\ninclusive',
      'android',
    );

    expect(selection.domain, ['example.com', 'second.example']);
    expect(selection.geoip, ['ir']);
    expect(selection.apps, ['com.example.one', 'com.example.two']);
    expect(selection.mode, SplitTunnelMode.onlySelected);
  });

  test('ignores leading and following whitespace', () {
    final selection = parseSelection(
      '  #  domain  \n  example.com  \n'
          '  #  geoip  \n  ir  \n'
          '  #  android  \n  com.example.one  \n'
          '  #  mode  \n  exclusive  ',
      'android',
    );

    expect(selection.domain, ['example.com']);
    expect(selection.geoip, ['ir']);
    expect(selection.apps, ['com.example.one']);
    expect(selection.mode, SplitTunnelMode.excludeSelected);
  });

  test('compatibility check ignores leading whitespace', () {
    final text = '  #  domain  \n  example.com';

    expect(text.trimLeft().startsWith('#'), isTrue);
    expect(parseSelection(text, 'android').domain, ['example.com']);
  });

  test('tags are case-insensitive', () {
    final selection = parseSelection(
      '#DoMaIn\nexample.com\n'
          '#ANDROID\ncom.example.one\n'
          '#MoDe\nInClUsIvE',
      'android',
    );

    expect(selection.domain, ['example.com']);
    expect(selection.apps, ['com.example.one']);
    expect(selection.mode, SplitTunnelMode.onlySelected);
  });

  test('missing leading tag fails parsing', () {
    expect(
      SplitTunnelSelectionClipboard.parse('example.com', 'android'),
      isNull,
    );
  });

  test('empty tag and items are ignored', () {
    final selection = parseSelection(
      '#\nignored\n#domain\nexample.com',
      'android',
    );

    expect(selection.domain, ['example.com']);
    expect(selection.hasDomainSection, isTrue);
  });

  test('no valid tag fails parsing', () {
    expect(
      SplitTunnelSelectionClipboard.parse('#\nignored', 'android'),
      isNull,
    );
    expect(
      SplitTunnelSelectionClipboard.parse('#unknown\nignored', 'android'),
      isNull,
    );
  });

  test('present empty or invalid-only sections replace old values', () {
    final empty = parseSelection('#domain\n#geoip\n#android', 'android');
    final invalid = parseSelection(
      '#domain\ninvalid\n#geoip\ninvalid\n#android\ninvalid',
      'android',
    );

    expect(empty.hasDomainSection, isTrue);
    expect(empty.hasGeoipSection, isTrue);
    expect(empty.hasAppsSection, isTrue);
    expect(invalid.hasDomainSection, isTrue);
    expect(invalid.hasGeoipSection, isTrue);
    expect(invalid.hasAppsSection, isTrue);
  });
}
