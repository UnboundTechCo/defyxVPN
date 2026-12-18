/// A finished speed test: Mbps down and up, and ping in ms.
class SpeedRecord {
  const SpeedRecord({
    required this.day,
    required this.download,
    required this.upload,
    required this.ping,
  });

  /// The day it ran, as `yyyy-mm-dd`; no time of day.
  final String day;
  final double download;
  final double upload;
  final int ping;

  Map<String, Object> toJson() => {
    'd': day,
    'down': download,
    'up': upload,
    'ping': ping,
  };

  static SpeedRecord? fromJson(Object? json) {
    if (json is! Map || json['d'] is! String) return null;
    final down = json['down'];
    final up = json['up'];
    final ping = json['ping'];
    if (down is! num || up is! num || ping is! int) return null;
    return SpeedRecord(
      day: json['d'] as String,
      download: down.toDouble(),
      upload: up.toDouble(),
      ping: ping,
    );
  }
}
