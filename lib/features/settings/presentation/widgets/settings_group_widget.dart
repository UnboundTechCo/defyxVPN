import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/focused_method_description.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/method_rows_scope.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/method_section_list.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/settings_group_dpad.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/settings_group_footer.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Moves `blocks[oldIndex]` so it ends up at [newIndex]. [blocks] holds the
/// item ids of each block in the list being reordered.
typedef BlockReorderCallback =
    void Function(List<List<String>> blocks, int oldIndex, int newIndex);

class SettingsGroupWidget extends ConsumerStatefulWidget {
  final SettingsGroup group;
  final Function(String, String)? onToggle;
  final VoidCallback? onReset;
  final BlockReorderCallback? onReorderBlocks;
  final ValueChanged<String>? onTogglePlan;

  /// Called when the user opens or closes a section or plan, by its key.
  final void Function(String key, bool expanded)? onExpandedChange;
  final Function(String)? onNavigate;
  final bool showSeparators;

  const SettingsGroupWidget({
    super.key,
    required this.group,
    this.onToggle,
    this.onReset,
    this.onReorderBlocks,
    this.onTogglePlan,
    this.onExpandedChange,
    this.onNavigate,
    this.showSeparators = false,
  });

  @override
  ConsumerState<SettingsGroupWidget> createState() =>
      _SettingsGroupWidgetState();
}

class _SettingsGroupWidgetState extends ConsumerState<SettingsGroupWidget> {
  final AnimationService _animationService = AnimationService();
  late final SettingsGroupDpad _dpad;

  /// Opened and closed sections and plans, shown before the saved group
  /// catches up.
  final Map<String, bool> _expanded = {};

  @override
  void initState() {
    super.initState();
    _dpad = SettingsGroupDpad(haptics: () => ref.read(hapticsProvider))
      ..addListener(_handleDpadChange);
  }

  @override
  void dispose() {
    _dpad.dispose();
    super.dispose();
  }

  void _handleDpadChange() {
    if (mounted) setState(() {});
  }

  void _setExpanded(String key, bool expanded) {
    if (ref.read(hapticsProvider)) {
      HapticFeedback.selectionClick();
    }
    setState(() => _expanded[key] = expanded);
    widget.onExpandedChange?.call(key, expanded);
  }

  void _handleDragReorder(
    List<List<String>> blocks,
    int oldIndex,
    int newIndex,
  ) {
    if (ref.read(hapticsProvider)) {
      HapticFeedback.lightImpact();
    }
    widget.onReorderBlocks?.call(blocks, oldIndex, newIndex);
  }

  Widget _buildDraggableItems() => MethodSectionList(
    MethodRowsScope(
      context: context,
      widget: widget,
      dpad: _dpad,
      expandedOverride: (key) => _expanded[key],
      setExpanded: _setExpanded,
      onDragReorder: _handleDragReorder,
    ),
  ).build();

  Widget _buildStaticItems() {
    final sortedItems = List.from(widget.group.items)
      ..sort((a, b) => (a.sortOrder ?? 0).compareTo(b.sortOrder ?? 0));

    return Column(
      children: sortedItems.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return SettingsItemWidget(
          key: ValueKey('${widget.group.id}_${item.id}_$index'),
          item: item,
          onToggle: () => widget.onToggle?.call(widget.group.id, item.id),
          onNavigate: widget.onNavigate,
          isDraggable: false,
          isLastItem: index == sortedItems.length - 1,
          showDragHandle: false,
          showSeparator: widget.showSeparators,
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Group title
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: 12.h, start: 4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    widget.group.title,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontFamily: AppTheme.fontFamily,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey[400],
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Settings items container with dark background
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16.r),
            ),
            padding: EdgeInsets.fromLTRB(2.w, 1.h, 2.w, 1.h),
            child: AnimatedContainer(
              duration: _animationService.adjustDuration(
                const Duration(milliseconds: 200),
              ),
              child: widget.group.isDraggable
                  ? _buildDraggableItems()
                  : _buildStaticItems(),
            ),
          ),

          if (widget.group.isDraggable)
            FocusedMethodDescription(
              items: widget.group.items,
              focusedKey: _dpad.focusedKey,
              highlightMode: _dpad.highlightMode,
            ),

          // Reset button for connection method
          if (widget.group.isDraggable && widget.onReset != null)
            SettingsGroupFooter(onReset: widget.onReset!),
        ],
      ),
    );

    // Back ends the D-pad move mode instead of leaving the screen.
    if (Router.maybeOf(context) == null) return content;
    return BackButtonListener(
      onBackButtonPressed: _dpad.handleBackButton,
      child: content,
    );
  }
}
