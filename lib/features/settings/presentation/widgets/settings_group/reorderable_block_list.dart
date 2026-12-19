import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A list the user can reorder: by dragging on touch screens, and with the
/// D-pad move mode on TV. [keys] holds one key per row.
class ReorderableBlockList extends StatelessWidget {
  const ReorderableBlockList({
    super.key,
    required this.groupId,
    required this.keys,
    required this.buildRow,
    required this.onReorder,
  });

  final String groupId;
  final List<String> keys;
  final Widget Function(int index) buildRow;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    Widget keyed(int index) => KeyedSubtree(
      key: ValueKey('${groupId}_${keys[index]}'),
      child: buildRow(index),
    );

    // On TV the rows go straight into the page's scroll view. A
    // ReorderableListView is a scrollable of its own, and Flutter's
    // directional focus prefers targets in the focused widget's scrollable,
    // so D-pad focus entering from above or below would skip the whole list.
    // TVs reorder with the D-pad move mode, not by dragging.
    if (TvSupport.isTv) {
      return Column(children: [for (var i = 0; i < keys.length; i++) keyed(i)]);
    }

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: keys.length,
      onReorderItem: onReorder,
      proxyDecorator: (child, index, animation) => Material(
        elevation: 8.0,
        color: const Color.fromRGBO(29, 29, 29, 1),
        borderRadius: BorderRadius.circular(12.r),
        child: child,
      ),
      itemBuilder: (context, index) => keyed(index),
    );
  }
}

/// Opens or closes [child] with a short size animation.
class Collapsible extends StatelessWidget {
  const Collapsible({super.key, required this.expanded, required this.child});

  final bool expanded;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AnimationService().adjustDuration(
        const Duration(milliseconds: 200),
      ),
      alignment: Alignment.topCenter,
      child: expanded ? child : const SizedBox(width: double.infinity),
    );
  }
}
