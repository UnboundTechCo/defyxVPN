enum MeasurementType { latency, download, upload }

/// What one direction of a test may use. It ends when the time or the data is
/// used up, whichever comes first.
class DirectionLimits {
  const DirectionLimits({
    required this.connections,
    required this.bytes,
    this.time = const Duration(seconds: 6),
  });

  /// Connections used at once. One alone spends most of a short test ramping
  /// up over a VPN's long round trip and reports a fraction of the speed.
  final int connections;
  final int bytes;
  final Duration time;
}

/// Tuning for the speed test. Endpoints and latency rules follow Cloudflare's
/// own engine (https://github.com/cloudflare/speedtest).
class SpeedMeasurementConfig {
  /// Latency probes; [latencyProbes] count, the ones before them don't: the
  /// first request of a run also pays for DNS, TCP, TLS and the proxy CONNECT.
  static const int latencyWarmUps = 1;
  static const int latencyProbes = 20;

  static const DirectionLimits download = DirectionLimits(
    connections: 4,
    bytes: 25000000,
  );
  static const DirectionLimits upload = DirectionLimits(
    connections: 12,
    bytes: 12000000,
  );

  /// What a whole test uses at most, as the page says before one: both
  /// limits and all that travels around them.
  static const int mostMegabytes = 50;

  /// Bytes on the line for each byte a test received or sent: headers,
  /// handshakes and what was still on its way when a direction ended.
  static const double lineOverhead = 1.15;

  /// An upload goes out in pieces, because the server says what it got only
  /// at the end of each. A piece answered within [quickAnswer], not counting
  /// the round trip, is followed by one twice its size.
  static const int firstUploadPiece = 50000;
  static const int largestUploadPiece = 1000000;
  static const Duration quickAnswer = Duration(seconds: 1);

  /// Connections an upload starts with. The others join after the first quick
  /// answer; on a slow line their pieces would only wait in a queue.
  static const int firstUploadConnections = 4;

  /// What a direction measured before a connection failed counts from here on.
  static const Duration minMeasuredTime = Duration(seconds: 1);

  static const String baseUrl = 'https://speed.cloudflare.com';
  static const String userAgent = 'Defyx VPN Speed Test';

  /// Local mixed (HTTP + SOCKS) inbound of the VPN core. Platforms whose
  /// tunnel does not carry the app's own traffic reach the VPN through it.
  static const String vpnProxyHost = '127.0.0.1';
  static const int vpnProxyPort = 5000;
  static const Duration vpnProxyProbeTimeout = Duration(milliseconds: 800);

  static const Duration connectTimeout = Duration(seconds: 10);

  /// Longest silence allowed between two chunks of a response. A connection
  /// the VPN dropped stalls instead of failing; this keeps one from freezing
  /// the test.
  static const Duration receiveTimeout = Duration(seconds: 10);

  /// Longest wait for the answer to one latency probe: a slower one is lost.
  static const Duration latencyTimeout = Duration(seconds: 4);

  /// Longest time allowed to send one piece of an upload.
  static const Duration sendTimeout = Duration(seconds: 15);

  /// How long to wait before the single retry of a rate-limited (429) request.
  static const Duration rateLimitRetryDelay = Duration(seconds: 1);
  static const Duration maxRateLimitRetryDelay = Duration(seconds: 3);

  static const int maxConsecutiveFailures = 3;
  static const int uploadChunkSize = 64 * 1024;
  static const Duration latencyGap = Duration(milliseconds: 10);
  static const Duration transferGap = Duration(milliseconds: 20);

  /// Bytes on the wire per payload byte (HTTP headers and framing).
  static const double transferOverhead = 1.005;

  static const double latencyPercentile = 0.5;

  /// Live speed: bytes are counted over windows of at least this length and
  /// smoothed with an exponential moving average.
  static const Duration liveSpeedWindow = Duration(milliseconds: 250);
  static const double liveSpeedSmoothing = 0.3;
  static const Duration liveSpeedUiInterval = Duration(milliseconds: 150);

  /// How long the final value of a direction stays on screen before the
  /// next direction starts.
  static const Duration phaseResultHold = Duration(milliseconds: 900);

  /// A finished test is reported as slow or unstable when any of these holds.
  static const double unstableMinSpeedMbps = 0.1;
  static const double unstableFailureRate = 0.2;
  static const int unstableJitterMs = 150;
}
