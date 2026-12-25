import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The country lists last fetched, and when.
class GeoSiteSnapshot {
  final List<GeoSiteList> lists;
  final DateTime fetchedAt;

  const GeoSiteSnapshot(this.lists, this.fetchedAt);
}

/// The last fetched country lists, kept on the device so a tunnel started
/// offline still gets them. They are public, so plain preferences hold them;
/// the user's pick stays with the other split tunnel settings.
class GeoSiteCache {
  static const _key = 'geo_sites_v1';

  Future<GeoSiteSnapshot?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return GeoSiteSnapshot([
        for (final item in json['lists'] as List<dynamic>)
          GeoSiteList.fromJson(item as Map<String, dynamic>),
      ], DateTime.parse(json['fetchedAt'] as String));
    } catch (e) {
      AppLog.error('Failed to read the saved geo sites: $e');
      return null;
    }
  }

  Future<void> write(List<GeoSiteList> lists, DateTime fetchedAt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'fetchedAt': fetchedAt.toUtc().toIso8601String(),
        'lists': [for (final list in lists) list.toJson()],
      }),
    );
  }
}
