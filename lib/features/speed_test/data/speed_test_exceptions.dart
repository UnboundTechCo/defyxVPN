class SpeedTestException implements Exception {
  final String message;
  const SpeedTestException(this.message);

  @override
  String toString() => message;
}

/// Thrown when the run was cancelled while a request was in flight.
class SpeedTestCancelled implements Exception {
  const SpeedTestCancelled();

  @override
  String toString() => 'Speed test cancelled';
}
