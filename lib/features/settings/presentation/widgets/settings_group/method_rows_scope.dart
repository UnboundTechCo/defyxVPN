import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/settings_group_dpad.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group_widget.dart';
import 'package:flutter/widgets.dart';

/// What the connection-method rows of a [SettingsGroupWidget] need from it.
class MethodRowsScope {
  const MethodRowsScope({
    required this.context,
    required this.widget,
    required this.dpad,
    required this.expandedOverride,
    required this.setExpanded,
    required this.onDragReorder,
  });

  final BuildContext context;
  final SettingsGroupWidget widget;
  final SettingsGroupDpad dpad;

  /// The open state the user just chose for a key, before the saved group
  /// catches up.
  final bool? Function(String key) expandedOverride;
  final void Function(String key, bool expanded) setExpanded;

  /// A drag on a touch screen moved `blocks[oldIndex]` to [newIndex].
  final void Function(List<List<String>> blocks, int oldIndex, int newIndex)
  onDragReorder;

  bool get canReorder => widget.onReorderBlocks != null;

  bool isExpanded(String key, {required bool byDefault}) =>
      expandedOverride(key) ?? widget.group.expanded[key] ?? byDefault;

  /// Moves the block [key] by [delta] with the D-pad.
  void moveBlock(
    String key,
    int delta,
    List<String> keys,
    List<List<String>> blocks,
  ) => dpad.moveBlock(
    key,
    delta,
    keys,
    widget.onReorderBlocks == null
        ? null
        : (from, to) => widget.onReorderBlocks!(blocks, from, to),
  );
}
