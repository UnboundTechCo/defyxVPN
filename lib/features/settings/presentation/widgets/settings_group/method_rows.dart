import 'package:defyx_vpn/features/connection_methods/domain/apps_order.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/apps_order_note.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/method_plan_header.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/method_location.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/method_rows_scope.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/reorderable_block_list.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/settings_item_caption.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Builds one method row, or a plan with its locations.
class MethodRows {
  const MethodRows(this.scope);

  final MethodRowsScope scope;

  Widget methodRow(
    SettingsItem item, {
    required int index,
    required List<String> keys,
    required List<List<String>> blocks,
    required bool isLast,
    required DateTime now,
    String? titleOverride,
    String? caption,
    bool compact = false,
    double indent = 0,
    bool disabled = false,
    Widget? leading,
  }) {
    final widget = scope.widget;
    final dpad = scope.dpad;
    // An expired method, or one in a plan that's off, isn't used, so its
    // switch shows off and can't be changed.
    final shown = disabled || item.isExpiredAt(now)
        ? item.copyWith(isAccessible: false, isEnabled: false)
        : item;
    final canMove = scope.canReorder && shown.isAccessible;

    return SettingsItemWidget(
      item: shown,
      titleOverride: titleOverride,
      caption: caption,
      compact: compact,
      indent: indent,
      leading: leading,
      onToggle: shown.isAccessible
          ? () => widget.onToggle?.call(widget.group.id, item.id)
          : null,
      onNavigate: widget.onNavigate,
      isDraggable: shown.isAccessible,
      isLastItem: isLast,
      showDragHandle: true,
      dragIndex: index,
      showSeparator: true,
      focusNode: dpad.focusNodeFor(item.id),
      onFocusChange: (hasFocus) => dpad.handleFocusChange(item.id, hasFocus),
      onSelectLongPress: canMove ? () => dpad.startMove(item.id) : null,
      isMoving: dpad.movingKey == item.id,
      onMove: (delta) => scope.moveBlock(item.id, delta, keys, blocks),
      onMoveEnd: dpad.endMove,
      dpadHint: _hint(item.id, canMove: canMove),
    );
  }

  Widget plan(
    MethodBlock plan, {
    required int index,
    required List<String> keys,
    required List<List<String>> blocks,
    required bool isLast,
    required bool expandedByDefault,
    required Set<String> disabledPlans,
    required DateTime now,
    required AppLocalizations l10n,
  }) {
    final widget = scope.widget;
    final dpad = scope.dpad;
    final planId = plan.planId!;
    // The plan's row takes its details from its own config, if it has one,
    // which is also listed under it as the subscription link. The row's
    // switch turns the whole plan on or off.
    final main = plan.main;
    final first = main ?? plan.items.first;
    final expanded = scope.isExpanded(plan.key, byDefault: expandedByDefault);
    final isOn = !disabledPlans.contains(planId);
    final canMove = scope.canReorder;
    final description = first.description;

    final locations = plan.items;
    final locationKeys = [for (final item in locations) item.id];
    final locationBlocks = [
      for (final id in locationKeys) [id],
    ];

    return Column(
      children: [
        MethodPlanHeader(
          title: first.planName ?? first.title,
          caption: methodCaption(first, now, l10n),
          isPremium: first.section == MethodSection.premium,
          isMarket: first.section == MethodSection.market,
          // Usage and server jump are per location, on the rows under the
          // plan; the plan's own icon tells what the plan is. Premium has
          // its badge for that.
          onInfo:
              first.section != MethodSection.premium &&
                  description != null &&
                  description.isNotEmpty
              ? () => ToastUtil.showToast(description)
              : null,
          isOn: isOn,
          onToggle: widget.onTogglePlan == null
              ? null
              : () => widget.onTogglePlan!(planId),
          expanded: expanded,
          onTap: () => scope.setExpanded(plan.key, !expanded),
          dragIndex: index,
          focusNode: dpad.focusNodeFor(plan.key),
          onFocusChange: (hasFocus) =>
              dpad.handleFocusChange(plan.key, hasFocus),
          onSelectLongPress: canMove ? () => dpad.startMove(plan.key) : null,
          isMoving: dpad.movingKey == plan.key,
          onMove: (delta) => scope.moveBlock(plan.key, delta, keys, blocks),
          onMoveEnd: dpad.endMove,
          dpadHint: _hint(plan.key, canMove: canMove),
          showSeparator: expanded || !isLast,
        ),
        Collapsible(
          expanded: expanded,
          child: Column(
            children: [
              if (AppsOrder.isSorted(widget.group, locations, now))
                AppsOrderNote(l10n.settingsMethodsFastestFirst, indent: 24.w),
              ReorderableBlockList(
                groupId: widget.group.id,
                keys: locationKeys,
                onReorder: (oldIndex, newIndex) =>
                    scope.onDragReorder(locationBlocks, oldIndex, newIndex),
                buildRow: (i) {
                  final location = locations[i];
                  final isMain = location.id == main?.id;
                  return methodRow(
                    location,
                    index: i,
                    keys: locationKeys,
                    blocks: locationBlocks,
                    isLast: isLast && i == locations.length - 1,
                    now: now,
                    titleOverride: methodLocationTitle(
                      scope.context,
                      location,
                      isMain: isMain,
                    ),
                    leading: MethodLocationLeading(location, isMain: isMain),
                    caption: location.isExpiredAt(now)
                        ? l10n.settingsMethodsExpired
                        : null,
                    compact: true,
                    indent: 24.w,
                    // Off with the plan; back on, each follows its own switch.
                    disabled: !isOn,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  String? _hint(String key, {required bool canMove}) => scope.dpad.hint(
    key,
    AppLocalizations.of(scope.context),
    canMove: canMove,
    canReorder: scope.canReorder,
  );
}
