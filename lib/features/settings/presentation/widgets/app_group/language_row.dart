import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/app_group/language_menu_option.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The language on the settings page, whose menu opens under the row. With a
/// remote, opening it moves the focus into it, and Back closes the menu
/// instead of leaving the page.
class LanguageRow extends ConsumerStatefulWidget {
  const LanguageRow({super.key});

  @override
  ConsumerState<LanguageRow> createState() => _LanguageRowState();
}

class _LanguageRowState extends ConsumerState<LanguageRow> {
  final MenuController _menu = MenuController();
  final FocusNode _row = FocusNode(debugLabel: 'LanguageRow');
  final FocusNode _firstOption = FocusNode(debugLabel: 'FirstLanguageOption');

  bool get _usingDpad =>
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void dispose() {
    _row.dispose();
    _firstOption.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_menu.isOpen) {
      _close();
      return;
    }
    _menu.open();
    // With a remote, move focus into the menu so a language can be chosen.
    if (_usingDpad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _menu.isOpen) _firstOption.requestFocus();
      });
    }
  }

  void _close() {
    _menu.close();
    if (_usingDpad && mounted) _row.requestFocus();
  }

  Future<bool> _handleBackButton() async {
    if (!_menu.isOpen) return false;
    _close();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final width = 180.w;
    final row = MenuAnchor(
      controller: _menu,
      childFocusNode: _row,
      // From the end of the row back over it, in either direction.
      alignmentOffset: Offset(-width, 4.h),
      consumeOutsideTap: true,
      useRootOverlay: true,
      style: MenuStyle(
        alignment: AlignmentDirectional.bottomEnd,
        backgroundColor: WidgetStateProperty.all(Colors.white),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
        elevation: WidgetStateProperty.all(8),
        padding: WidgetStateProperty.all(EdgeInsets.zero),
      ),
      menuChildren: [
        ConstrainedBox(
          // Room for all languages, unless the screen is too short.
          constraints: BoxConstraints(maxHeight: 280.h),
          child: SingleChildScrollView(
            // The menu gives its own scroll controller to its children; two
            // scroll views on one controller fail.
            primary: false,
            child: SizedBox(
              width: width,
              child: Column(mainAxisSize: MainAxisSize.min, children: _options),
            ),
          ),
        ),
      ],
      child: _rowItem,
    );

    if (Router.maybeOf(context) == null) return row;
    return BackButtonListener(
      onBackButtonPressed: _handleBackButton,
      child: row,
    );
  }

  Widget get _rowItem {
    final l10n = AppLocalizations.of(context);
    final chosen = ref.watch(languageProvider);
    return SettingsItemWidget(
      item: SettingsItem(
        id: 'language',
        title: l10n.language,
        isEnabled: true,
        isAccessible: true,
        itemType: SettingsItemType.navigation,
        subtitle: chosen.isAutoDetect
            ? l10n.settingsAutoDetect
            : languageLabel(l10n, chosen.language),
      ),
      focusNode: _row,
      onToggle: _toggle,
      showSeparator: true,
    );
  }

  List<Widget> get _options {
    final l10n = AppLocalizations.of(context);
    final chosen = ref.watch(languageProvider);
    final notifier = ref.read(languageProvider.notifier);
    return [
      LanguageMenuOption(
        label: l10n.settingsAutoDetect,
        selected: chosen.isAutoDetect,
        focusNode: _firstOption,
        onTap: () {
          notifier.enableAutoDetect();
          _close();
        },
      ),
      for (final language in AppLanguage.values)
        LanguageMenuOption(
          label: languageLabel(l10n, language),
          selected: !chosen.isAutoDetect && chosen.language == language,
          onTap: () {
            notifier.changeLanguage(language);
            _close();
          },
        ),
    ];
  }
}
