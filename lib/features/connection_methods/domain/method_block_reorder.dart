import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// Moves `blocks[oldIndex]` so it ends up at [newIndex]. The moved items
/// take the order numbers the blocks already used, so nothing else in the
/// list moves. Returns [items] itself when nothing moves.
List<SettingsItem> reorderMethodBlocks(
  List<SettingsItem> items,
  List<List<String>> blocks,
  int oldIndex,
  int newIndex,
) {
  if (oldIndex < 0 ||
      oldIndex >= blocks.length ||
      newIndex < 0 ||
      newIndex >= blocks.length ||
      oldIndex == newIndex) {
    return items;
  }

  final byId = {for (final item in items) item.id: item};
  final ids = [for (final block in blocks) ...block];
  if (!ids.every(byId.containsKey)) return items;

  final slots = [for (final id in ids) byId[id]!.sortOrder ?? 0]..sort();
  final moved = [...blocks];
  moved.insert(newIndex, moved.removeAt(oldIndex));
  final newOrder = <String, int>{};
  var slot = 0;
  for (final block in moved) {
    for (final id in block) {
      newOrder[id] = slots[slot++];
    }
  }

  return MethodLayout.normalize([
    for (final item in items)
      newOrder.containsKey(item.id)
          ? item.copyWith(sortOrder: newOrder[item.id])
          : item,
  ]);
}
