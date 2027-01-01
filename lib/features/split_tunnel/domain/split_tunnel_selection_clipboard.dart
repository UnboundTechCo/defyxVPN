import 'popular_apps.dart';
import 'split_tunnel_path_validation.dart';
import 'split_tunnel_selection_import.dart';
import 'split_tunnel_config.dart';

class SplitTunnelSelectionClipboard {
  static final RegExp _packageName = RegExp(
    r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$',
  );
  static final RegExp _lineBreak = RegExp(r'\r\n|\n|\r');

  static String exportSelection(
    SplitTunnelMode mode,
    Iterable<SplitTunnelRule> rules,
    Iterable<String> apps,
    String os,
  ) {
    final lines = <String>[
      if (mode != SplitTunnelMode.off) ...['#mode', _modeValue(mode)],
      for (final type in SplitTunnelRuleType.values)
        ..._ruleSection(type, rules),
      '#$os',
      ...apps,
    ];
    return lines.join('\n');
  }

  static Iterable<String> _ruleSection(
    SplitTunnelRuleType type,
    Iterable<SplitTunnelRule> rules,
  ) {
    final values = rules.where((rule) => rule.type == type).map((r) => r.value);
    return ['#${type.name}', ...values];
  }

  static String _modeValue(SplitTunnelMode mode) => switch (mode) {
    SplitTunnelMode.off => 'off',
    SplitTunnelMode.excludeSelected => 'exclusive',
    SplitTunnelMode.onlySelected => 'inclusive',
  };

  static SplitTunnelSelectionImport? parse(String text, String os) {
    final lines = text
        .split(_lineBreak)
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.isEmpty || !lines.first.startsWith('#')) return null;
    var tag = '';
    var domain = <String>[];
    var geoip = <String>[];
    var apps = <String>[];
    var domainPresent = false;
    var geoipPresent = false;
    var appsPresent = false;
    var validTagSeen = false;
    var modeSeen = false;
    var modeItemCount = 0;
    SplitTunnelMode? modeValue;
    bool finishSection() {
      if (tag == 'domain') {
        domainPresent = true;
        validTagSeen = true;
      } else if (tag == 'geoip') {
        geoipPresent = true;
        validTagSeen = true;
      } else if (tag == os) {
        appsPresent = true;
        validTagSeen = true;
      } else if (tag == 'mode') {
        if (modeItemCount != 1) return false;
        validTagSeen = true;
      }
      return true;
    }

    for (final line in lines) {
      if (line.startsWith('#')) {
        if (!finishSection()) return null;
        tag = line.substring(1).trim().toLowerCase();
        if (tag.isEmpty) {
          tag = '';
          continue;
        }
        if (tag == 'mode') {
          if (modeSeen) return null;
          modeSeen = true;
          modeItemCount = 0;
          modeValue = null;
        }
        continue;
      }
      if (tag == 'domain') {
        final value = SplitTunnelRule.normalize(
          SplitTunnelRuleType.domain,
          line,
        );
        if (value != null) domain.add(value);
      } else if (tag == 'geoip') {
        final value = SplitTunnelRule.normalize(
          SplitTunnelRuleType.geoip,
          line,
        );
        if (value != null) geoip.add(value);
      } else if (tag == 'mode') {
        modeItemCount++;
        final parsed = _mode(line);
        if (parsed == null) return null;
        modeValue = parsed;
      } else if (tag == 'android') {
        if (os == 'android') {
          if (_packageName.hasMatch(line)) apps.add(line);
        }
      } else if (tag == 'ios') {
        if (os == 'ios') {
          if (_popularId(line)) apps.add(line);
        }
      } else if (tag == 'macos') {
        if (os == 'macos') {
          if (_popularId(line)) apps.add(line);
        }
      } else if (tag == 'windows') {
        if (os == 'windows') {
          if (isValidWindowsPath(line)) apps.add(line);
        }
      } else if (tag == 'linux') {
        if (os == 'linux') {
          if (isValidLinuxPath(line)) apps.add(line);
        }
      }
    }
    if (!finishSection()) return null;
    if (!validTagSeen) return null;
    return SplitTunnelSelectionImport(
      domain: domain.toSet().toList(),
      geoip: geoip.toSet().toList(),
      apps: apps.toSet().toList(),
      hasDomainSection: domainPresent,
      hasGeoipSection: geoipPresent,
      hasAppsSection: appsPresent,
      mode: modeSeen ? modeValue : null,
    );
  }

  static SplitTunnelMode? _mode(String value) =>
      switch (value.trim().toLowerCase()) {
        'off' => SplitTunnelMode.off,
        'inclusive' || 'only' || 'onlyselected' => SplitTunnelMode.onlySelected,
        'exclusive' ||
        'exclude' ||
        'excludeselected' => SplitTunnelMode.excludeSelected,
        _ => null,
      };

  static bool _popularId(String value) =>
      popularApps.any((app) => app.id == value);

  static SplitTunnelSelectionImport? parseLegacy(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    var lines = trimmed
        .split(_lineBreak)
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.length == 1 && lines.first.contains(',')) {
      lines = lines.first
          .split(',')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();
    }
    SplitTunnelMode? mode;
    if (lines.isNotEmpty) {
      final first = lines.first.trim().toLowerCase();
      if (first == 'true' || first == 'false') {
        mode = first == 'true'
            ? SplitTunnelMode.excludeSelected
            : SplitTunnelMode.onlySelected;
        lines.removeAt(0);
      }
    }
    final apps = lines.where(_packageName.hasMatch).toSet().toList();
    if (apps.isEmpty) return null;
    return SplitTunnelSelectionImport(
      apps: apps,
      mode: mode,
      hasAppsSection: true,
    );
  }
}
