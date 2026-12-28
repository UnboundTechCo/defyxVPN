import 'package:defyx_vpn/features/connection_methods/domain/apps_order.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/apps_order_note.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/method_section_header.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/method_rows.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/method_rows_scope.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/reorderable_block_list.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/settings_item_caption.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Builds the connection-method group: one collapsible section per source,
/// then the navigation rows.
class MethodSectionList {
  const MethodSectionList(this.scope);

  final MethodRowsScope scope;

  Widget build() {
    final group = scope.widget.group;
    final l10n = AppLocalizations.of(scope.context);
    final now = DateTime.now();
    final disabledPlans = group.disabledPlans.toSet();
    // Sections without methods are left out.
    final sections = MethodLayout.sections(
      group.items.where((item) => item.itemType != SettingsItemType.navigation),
    );
    final navigationItems = group.items
        .where((item) => item.itemType == SettingsItemType.navigation)
        .toList();

    return Column(
      children: [
        for (var i = 0; i < sections.length; i++)
          ..._section(
            sections[i],
            isFirst: i == 0,
            isOnly: sections.length == 1,
            disabledPlans: disabledPlans,
            now: now,
            l10n: l10n,
          ),
        ...navigationItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return SettingsItemWidget(
            key: ValueKey('${group.id}_nav_${item.id}'),
            item: item,
            onToggle: () {},
            onNavigate: scope.widget.onNavigate,
            isDraggable: false,
            isLastItem: index == navigationItems.length - 1,
            showDragHandle: false,
            showSeparator: index < navigationItems.length - 1,
            onFocusChange: (hasFocus) =>
                scope.dpad.handleFocusChange(item.id, hasFocus),
          );
        }),
      ],
    );
  }

  List<Widget> _section(
    MethodSectionGroup section, {
    required bool isFirst,
    required bool isOnly,
    required Set<String> disabledPlans,
    required DateTime now,
    required AppLocalizations l10n,
  }) {
    final rows = MethodRows(scope);
    final dpad = scope.dpad;
    final key = MethodLayout.sectionKey(section.section);
    // The first section starts open. When it's the only one (a user with
    // just the free methods), it opens every time, even if it was closed
    // back when paid sections were above it, so the page never looks empty.
    final expanded = isOnly
        ? scope.expandedOverride(key) ?? true
        : scope.isExpanded(key, byDefault: isFirst);
    final items = section.items.toList();
    final active = items
        .where((item) => MethodLayout.isActive(item, disabledPlans, now))
        .length;

    final blocks = section.blocks;
    final keys = [for (final block in blocks) block.key];
    final blockIds = [for (final block in blocks) block.itemIds];
    final onlyPlan = blocks.where((block) => block.isPlan).length == 1;
    // In the other sections each plan has a list of its own.
    final bestFirst =
        section.section == MethodSection.builtIn &&
        AppsOrder.isSorted(scope.widget.group, items, now);

    return [
      MethodSectionHeader(
        key: ValueKey('${scope.widget.group.id}_$key'),
        title: methodSectionTitle(section.section, l10n),
        summary: l10n.settingsMethodsOnCount(active, items.length),
        expanded: expanded,
        showDivider: !isFirst,
        focusNode: dpad.focusNodeFor(key),
        onFocusChange: (hasFocus) => dpad.handleFocusChange(key, hasFocus),
        onTap: () => scope.setExpanded(key, !expanded),
      ),
      Collapsible(
        expanded: expanded,
        child: Column(
          children: [
            if (bestFirst) AppsOrderNote(l10n.settingsMethodsBestFirst),
            ReorderableBlockList(
              groupId: scope.widget.group.id,
              keys: keys,
              onReorder: (oldIndex, newIndex) =>
                  scope.onDragReorder(blockIds, oldIndex, newIndex),
              buildRow: (index) {
                final block = blocks[index];
                final isLast = index == blocks.length - 1;
                if (block.isPlan) {
                  return rows.plan(
                    block,
                    index: index,
                    keys: keys,
                    blocks: blockIds,
                    isLast: isLast,
                    expandedByDefault: onlyPlan,
                    disabledPlans: disabledPlans,
                    now: now,
                    l10n: l10n,
                  );
                }
                final item = block.items.single;
                return rows.methodRow(
                  item,
                  index: index,
                  keys: keys,
                  blocks: blockIds,
                  isLast: isLast,
                  now: now,
                  caption: methodCaption(item, now, l10n),
                );
              },
            ),
          ],
        ),
      ),
    ];
  }
}
