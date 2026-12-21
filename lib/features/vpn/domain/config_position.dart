/// Where the connection is among the configs of its step: the [item]th of
/// [items], counting from 1. Zero when the core didn't say: before it
/// connects, with an older core, or on a config the step no longer lists.
class ConfigPosition {
  const ConfigPosition({this.item = 0, this.items = 0});

  static const _prefix = 'Data: Config item: ';

  final int item;
  final int items;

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

  @override
  bool operator ==(Object other) =>
      other is ConfigPosition && other.item == item && other.items == items;

  @override
  int get hashCode => Object.hash(item, items);

  @override
  String toString() => 'ConfigPosition($item/$items)';
}
