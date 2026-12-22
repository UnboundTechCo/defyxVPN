import 'dart:math';

/// Where the user's question waits in line for the assistant (Premium users'
/// questions go first): [position] 1 is next, [eta] the server's estimate.
class ChatLine {
  const ChatLine({required this.position, required this.eta});

  final int position;
  final Duration eta;

  /// Whole minutes to show, at least one.
  int get minutes => max(1, (eta.inSeconds / 60).ceil());

  /// Null without a usable place: the question is not in line.
  static ChatLine? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final position = json['position'];
    final eta = json['etaSeconds'];
    if (position is! int || position < 1) return null;
    return ChatLine(
      position: position,
      eta: Duration(seconds: eta is int && eta > 0 ? eta : 0),
    );
  }
}
