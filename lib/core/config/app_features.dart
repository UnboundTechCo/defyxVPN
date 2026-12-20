import 'package:flutter/foundation.dart';

/// Features this build ships. Hidden ones keep their code but show no entry
/// point, and do no background work for it.
///
/// The first release after the refactor ships without the Defyx Assistant,
/// stories and Insights.
abstract final class AppFeatures {
  static const bool _assistant = false;
  static const bool _stories = false;
  static const bool _insights = false;

  /// Lets a test turn a feature on or off.
  @visibleForTesting
  static bool? debugAssistant;
  @visibleForTesting
  static bool? debugStories;
  @visibleForTesting
  static bool? debugInsights;

  /// The Defyx Assistant chat, its button and its settings.
  static bool get assistant => debugAssistant ?? _assistant;

  /// Stories on the nav bar's info button.
  static bool get stories => debugStories ?? _stories;

  /// The Insights tab and the history it keeps.
  static bool get insights => debugInsights ?? _insights;

  /// Turns every feature on, for the tests written against them.
  @visibleForTesting
  static void debugEnableAll() {
    debugAssistant = true;
    debugStories = true;
    debugInsights = true;
  }

  @visibleForTesting
  static void debugReset() {
    debugAssistant = null;
    debugStories = null;
    debugInsights = null;
  }
}
