/// Tuning and pure rules of the dino game, kept apart from Flame so they
/// can be tested.
abstract final class DinoRules {
  static const double baseSpeed = 300;
  static const double speedIncrement = 20;
  static const double spawnInterval = 1.2;
  static const double firstCloudInterval = 3.0;
  static const double animationInterval = 0.08;

  /// How far above the bottom edge the dino stands.
  static const double groundGap = 46;

  /// Score shown for [distance] pixels travelled.
  static int scoreFor(double distance) => (distance / 10).floor();

  /// New ground speed once [score] reaches a multiple of 100, else null.
  static double? speedFor(int score) {
    if (score > 0 && score % 100 == 0) {
      return baseSpeed + (score ~/ 100) * speedIncrement;
    }
    return null;
  }

  /// The five digits shown for [value], zero-padded.
  static List<int> digitsOf(int value) =>
      value.toString().padLeft(5, '0').split('').map(int.parse).toList();

  /// Clouds in one group, from a uniform [chance] in [0, 1).
  static int cloudCountFor(double chance) {
    if (chance < 0.4) return 1;
    if (chance < 0.7) return 2;
    if (chance < 0.9) return 3;
    return 4;
  }

  /// Seconds until the next cloud group, from a uniform [roll] in [0, 1).
  static double cloudIntervalFor(double roll) => 1.5 + roll * 4.5;
}
