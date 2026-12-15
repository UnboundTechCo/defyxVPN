/// The GA4 Measurement Protocol request body DesktopAnalytics sends, and the
/// clean-up of what goes into it. Pure: no platform, storage or network.
abstract final class DesktopAnalyticsPayload {
  // Measurement Protocol limits.
  static const _maxParams = 25;
  static const _maxNameLength = 40;
  static const _maxParamValueLength = 100;
  static const _maxUserPropertyLength = 36;

  /// The request body for one event.
  static Map<String, Object?> build({
    required String clientId,
    required int sessionId,
    required String name,
    Map<String, Object>? parameters,
    String? userId,
    Map<String, String> userProperties = const {},
    Map<String, String> device = const {},
  }) {
    final params = <String, Object>{};
    for (final entry in (parameters ?? const <String, Object>{}).entries) {
      // Leave room for the two session fields below.
      if (params.length >= _maxParams - 2) break;
      params[_truncate(entry.key, _maxNameLength)] = _paramValue(entry.value);
    }
    // Without these GA4 leaves the event out of sessions and active users.
    params['session_id'] = sessionId;
    params['engagement_time_msec'] = 100;

    return {
      'client_id': clientId,
      if (userId != null) 'user_id': userId,
      if (userProperties.isNotEmpty)
        'user_properties': {
          for (final entry in userProperties.entries)
            _truncate(entry.key, _maxNameLength): {
              'value': _truncate(entry.value, _maxUserPropertyLength),
            },
        },
      if (device.isNotEmpty) 'device': device,
      'events': [
        {'name': _truncate(name, _maxNameLength), 'params': params},
      ],
    };
  }

  static Object _paramValue(Object value) =>
      value is num ? value : _truncate(value.toString(), _maxParamValueLength);

  static String _truncate(String value, int max) =>
      value.length <= max ? value : value.substring(0, max);

  static final _ipv4 = RegExp(r'\b\d{1,3}(?:\.\d{1,3}){3}\b');
  static final _ipv6 = RegExp(r'(?:[0-9a-fA-F]{0,4}:){2,7}[0-9a-fA-F]{0,4}');

  /// The error's message, cut to fit one event field, with IP addresses (VPN
  /// servers among them) and the user's home folder taken out.
  static String describeError(Object error, {String? home}) {
    var text = error.toString();
    if (home != null && home.isNotEmpty) {
      text = text.replaceAll(home, '~');
    }
    text = text
        .replaceAll(_ipv4, '<ip>')
        .replaceAll(_ipv6, '<ip>')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return _truncate(text, _maxParamValueLength);
  }

  /// A short version from [Platform.operatingSystemVersion]: Windows reports
  /// `"Windows 10 Pro" 10.0 (Build 19045)`, Linux the full kernel string.
  static String osVersion(String raw) {
    final windows = RegExp(r'(\d+\.\d+) \(Build (\d+)\)').firstMatch(raw);
    if (windows != null) return '${windows[1]}.${windows[2]}';
    return RegExp(r'\d+(?:\.\d+)+(?:-[\w.-]+)?').firstMatch(raw)?[0] ?? '';
  }
}
