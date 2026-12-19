import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';

/// One completed download or upload.
class TransferSample {
  final int bytes;

  /// Time the transfer took, as Cloudflare's engine counts it: for downloads
  /// the whole request minus the server's own processing time, for uploads
  /// the time until the response headers arrive.
  final Duration duration;

  const TransferSample({required this.bytes, required this.duration});

  double get mbps {
    final micros = duration.inMicroseconds;
    if (micros <= 0) return 0;
    // bits per microsecond == megabits per second
    return bytes * SpeedMeasurementConfig.transferOverhead * 8 / micros;
  }
}
