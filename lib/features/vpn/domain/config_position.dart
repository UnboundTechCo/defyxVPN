/// Where the connection is among the configs of its step: the [item]th of
/// [items], counting from 1. Zero when the core didn't say: before it
/// connects, with an older core, or on a config the step no longer lists.
/// [back] is how many places it was connected at before, that a move back
/// returns to.
class ConfigPosition {
  const ConfigPosition({this.item = 0, this.items = 0, this.back = 0});

  static const _prefix = 'Data: Config item: ';
  static const _historyPrefix = 'Data: Config history: ';

  final int item;
  final int items;
  final int back;

  /// Reads the core's "Data: Config item: 2/5"; null for any other message.
  static ConfigPosition? parse(String message) {
    if (!message.startsWith(_prefix)) return null;
    final parts = message.substring(_prefix.length).trim().split('/');
    if (parts.length != 2) return null;
    final item = int.tryParse(parts[0]);
    final items = int.tryParse(parts[1]);
    if (item == null || items == null || item < 0 || items < 0) return null;
    return ConfigPosition(item: item, items: items);
  }

  /// Reads the core's "Data: Config history: 3" into [back]; null for any
  /// other message.
  static int? parseBack(String message) {
    if (!message.startsWith(_historyPrefix)) return null;
    final back = int.tryParse(message.substring(_historyPrefix.length).trim());
    return back == null || back < 0 ? null : back;
  }

  /// This position on the [item]th config of [items], or with [back].
  ConfigPosition copyWith({int? item, int? items, int? back}) => ConfigPosition(
    item: item ?? this.item,
    items: items ?? this.items,
    back: back ?? this.back,
  );

  @override
  bool operator ==(Object other) =>
      other is ConfigPosition &&
      other.item == item &&
      other.items == items &&
      other.back == back;

  @override
  int get hashCode => Object.hash(item, items, back);

  @override
  String toString() => 'ConfigPosition($item/$items, back $back)';
}
