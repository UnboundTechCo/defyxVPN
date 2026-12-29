import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/language_menu_option.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The language row and its menu. With a remote, opening the menu moves
/// focus into it, and Back closes the menu instead of the dialog.
class DiagnosticsLanguageRow extends ConsumerStatefulWidget {
  const DiagnosticsLanguageRow({super.key});

  @override
  ConsumerState<DiagnosticsLanguageRow> createState() =>
      _DiagnosticsLanguageRowState();
}

class _DiagnosticsLanguageRowState
    extends ConsumerState<DiagnosticsLanguageRow> {
  final MenuController _languageMenuController = MenuController();
  final FocusNode _languageTriggerFocusNode = FocusNode(
    debugLabel: 'LanguageMenuTrigger',
  );
  final FocusNode _firstLanguageOptionFocusNode = FocusNode(
    debugLabel: 'FirstLanguageOption',
  );

  bool get _usingDpad =>
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void dispose() {
    _languageTriggerFocusNode.dispose();
    _firstLanguageOptionFocusNode.dispose();
    super.dispose();
  }

  void _toggleLanguageMenu() {
    if (_languageMenuController.isOpen) {
      _closeLanguageMenu();
      return;
    }
    _languageMenuController.open();
    // With a remote, move focus into the menu so a language can be chosen.
    if (_usingDpad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _languageMenuController.isOpen) {
          _firstLanguageOptionFocusNode.requestFocus();
        }
      });
    }
  }

  void _closeLanguageMenu() {
    _languageMenuController.close();
    if (_usingDpad && mounted) _languageTriggerFocusNode.requestFocus();
  }

  /// Back closes the language menu instead of the dialog.
  Future<bool> _handleBackButton() async {
    if (!_languageMenuController.isOpen) return false;
    _closeLanguageMenu();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageState = ref.watch(languageProvider);
    final languageNotifier = ref.read(languageProvider.notifier);
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ExcludeSemantics(
            child: GestureDetector(
              onTap: _toggleLanguageMenu,
              behavior: HitTestBehavior.opaque,
              child: Text(
                l10n.language.toUpperCase(),
                style: diagnosticsLabelStyle(),
              ),
            ),
          ),
          MenuAnchor(
            controller: _languageMenuController,
            childFocusNode: _languageTriggerFocusNode,
            alignmentOffset: Offset(0, 4.h),
            consumeOutsideTap: true,
            useRootOverlay: true,
            style: MenuStyle(
              alignment: AlignmentDirectional.bottomEnd,
              backgroundColor: WidgetStateProperty.all(Colors.white),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              elevation: WidgetStateProperty.all(8),
              padding: WidgetStateProperty.all(EdgeInsets.zero),
            ),
            menuChildren: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 220.h),
                child: SingleChildScrollView(
                  // The menu gives its own scroll controller to its children;
                  // two scroll views on one controller fail.
                  primary: false,
                  child: SizedBox(
                    width: 180.w,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LanguageMenuOption(
                          label: l10n.settingsAutoDetect,
                          selected: languageState.isAutoDetect,
                          focusNode: _firstLanguageOptionFocusNode,
                          onTap: () {
                            languageNotifier.enableAutoDetect();
                            _closeLanguageMenu();
                          },
                        ),
                        ...AppLanguage.values.map(
                          (language) => LanguageMenuOption(
                            label: languageLabel(l10n, language),
                            selected:
                                !languageState.isAutoDetect &&
                                languageState.language == language,
                            onTap: () {
                              languageNotifier.changeLanguage(language);
                              _closeLanguageMenu();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            builder: (context, controller, child) {
              // First control in the dialog, so it gets focus on TV.
              return Semantics(
                label: l10n.language,
                child: TvFocusable(
                  focusNode: _languageTriggerFocusNode,
                  autofocus: TvSupport.isTv,
                  onTap: _toggleLanguageMenu,
                  borderRadius: BorderRadius.circular(6.r),
                  ringOutset: 4,
                  child: child!,
                ),
              );
            },
            child: Text(
              languageState.isAutoDetect
                  ? l10n.settingsAutoDetect
                  : languageLabel(l10n, languageState.language),
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppTheme.fontFamily,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );

    if (Router.maybeOf(context) == null) return row;
    return BackButtonListener(
      onBackButtonPressed: _handleBackButton,
      child: row,
    );
  }
}
