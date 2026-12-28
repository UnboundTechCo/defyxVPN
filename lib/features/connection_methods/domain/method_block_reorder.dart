import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// Moves `blocks[oldIndex]` so it ends up at [newIndex]. Returns [items]
/// itself when nothing moves.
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

  final moved = [...blocks];
  moved.insert(newIndex, moved.removeAt(oldIndex));
  return withRowsInOrder(items, [for (final block in moved) ...block]);
}

/// [items] with the ones of [ids] in that order. They take the order numbers
/// they already used among them, so nothing else in the list moves. Returns
/// [items] itself when one of [ids] isn't there.
List<SettingsItem> withRowsInOrder(List<SettingsItem> items, List<String> ids) {
  final byId = {for (final item in items) item.id: item};
  if (!ids.every(byId.containsKey)) return items;

  final slots = [for (final id in ids) byId[id]!.sortOrder ?? 0]..sort();
  final newOrder = {for (final (i, id) in ids.indexed) id: slots[i]};
  return MethodLayout.normalize([
    for (final item in items)
      newOrder.containsKey(item.id)
          ? item.copyWith(sortOrder: newOrder[item.id])
          : item,
  ]);
}
