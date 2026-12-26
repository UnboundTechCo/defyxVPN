import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

class SettingsGroup {
  final String id;
  final String title;
  final List<SettingsItem> items;
  final bool isDraggable;

  /// Plans the user switched off. Their locations keep their own switches, so
  /// switching the plan back on restores them.
  final List<String> disabledPlans;

  /// Sections and plans the user opened or closed, by their layout key.
  /// Ones not listed use their default.
  final Map<String, bool> expanded;

  /// Whether the user sorted the built-in connection methods. Null for other
  /// groups, and in settings an older version saved until they are synced.
  final bool? builtInSorted;

  /// Plans whose countries the user sorted or switched on or off. Null as
  /// [builtInSorted] is.
  final List<String>? sortedPlans;

  /// The titles of the connection methods that connect well, the best first,
  /// as the core ranked them after the last connection.
  final List<String> bestMethods;

  SettingsGroup({
    required this.id,
    required this.title,
    required this.items,
    required this.isDraggable,
    this.disabledPlans = const [],
    this.expanded = const {},
    this.builtInSorted,
    this.sortedPlans,
    this.bestMethods = const [],
  });

  SettingsGroup copyWith({
    String? id,
    String? title,
    List<SettingsItem>? items,
    bool? isDraggable,
    List<String>? disabledPlans,
    Map<String, bool>? expanded,
    bool? builtInSorted,
    List<String>? sortedPlans,
    List<String>? bestMethods,
  }) {
    return SettingsGroup(
      id: id ?? this.id,
      title: title ?? this.title,
      items: items ?? this.items,
      isDraggable: isDraggable ?? this.isDraggable,
      disabledPlans: disabledPlans ?? this.disabledPlans,
      expanded: expanded ?? this.expanded,
      builtInSorted: builtInSorted ?? this.builtInSorted,
      sortedPlans: sortedPlans ?? this.sortedPlans,
      bestMethods: bestMethods ?? this.bestMethods,
    );
  }

  factory SettingsGroup.fromJson(Map<String, dynamic> json) {
    final expanded = json['expanded'];
    return SettingsGroup(
      id: json['id'] as String,
      title: json['title'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => SettingsItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      isDraggable: json['isDraggable'] as bool,
      disabledPlans: _strings(json['disabledPlans']) ?? const [],
      expanded: {
        if (expanded is Map)
          for (final entry in expanded.entries)
            if (entry.key is String && entry.value is bool)
              entry.key as String: entry.value as bool,
      },
      builtInSorted: json['builtInSorted'] as bool?,
      sortedPlans: _strings(json['sortedPlans']),
      bestMethods: _strings(json['bestMethods']) ?? const [],
    );
  }

  /// The strings in the saved list [value], or null when none was saved.
  static List<String>? _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : null;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'items': items.map((item) => item.toJson()).toList(),
      'isDraggable': isDraggable,
      'disabledPlans': disabledPlans,
      'expanded': expanded,
      if (builtInSorted != null) 'builtInSorted': builtInSorted,
      if (sortedPlans != null) 'sortedPlans': sortedPlans,
      if (bestMethods.isNotEmpty) 'bestMethods': bestMethods,
    };
  }
}
