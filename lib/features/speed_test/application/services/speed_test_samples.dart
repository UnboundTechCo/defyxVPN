/// Everything measured during one run.
class SpeedTestSamples {
  double downloadMbps = 0;
  double uploadMbps = 0;

  /// Ping samples in milliseconds, without the warm-up probe.
  final List<int> latenciesMs = [];

  /// Latency probes sent and lost (warm-up excluded).
  int latencyAttempts = 0;
  int latencyFailures = 0;

  /// All requests of the run, for the stability check: one for each latency
  /// probe and one for each connection of a direction.
  int requestAttempts = 0;
  int requestFailures = 0;

  /// What the measurements of both directions received and sent.
  int transferredBytes = 0;
}
