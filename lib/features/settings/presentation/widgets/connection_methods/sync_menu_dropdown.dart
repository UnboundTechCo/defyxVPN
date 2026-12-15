import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/shared/widgets/quick_menu_item.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/flowline_file_import.dart';

class SyncMenuDropdown extends ConsumerStatefulWidget {
  const SyncMenuDropdown({super.key});

  @override
  ConsumerState<SyncMenuDropdown> createState() => _SyncMenuDropdownState();
}

class _SyncMenuDropdownState extends ConsumerState<SyncMenuDropdown>
    with SingleTickerProviderStateMixin {
  final AnimationService _animationService = AnimationService();
  final MenuController _menuController = MenuController();
  final FocusNode _triggerFocusNode = FocusNode(debugLabel: 'SyncMenuTrigger');
  final FocusNode _firstItemFocusNode = FocusNode(
    debugLabel: 'SyncMenuFirstItem',
  );
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: _animationService.adjustDuration(
        const Duration(milliseconds: 500),
      ),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _triggerFocusNode.dispose();
    _firstItemFocusNode.dispose();
    super.dispose();
  }

  bool get _usingDpad =>
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  void _toggleMenu() {
    if (_menuController.isOpen) {
      _closeMenu();
      return;
    }
    _menuController.open();
    // With a remote, move focus into the menu so an item can be chosen.
    if (_usingDpad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _menuController.isOpen) {
          _firstItemFocusNode.requestFocus();
        }
      });
    }
  }

  void _closeMenu() {
    _menuController.close();
    if (_usingDpad && mounted) _triggerFocusNode.requestFocus();
  }

  /// Back closes an open menu instead of leaving the screen.
  Future<bool> _handleBackButton() async {
    if (!_menuController.isOpen) return false;
    _closeMenu();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final menu = MenuAnchor(
      controller: _menuController,
      childFocusNode: _triggerFocusNode,
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(const Color(0xFFd1d1d1)),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
        elevation: WidgetStateProperty.all(8),
        padding: WidgetStateProperty.all(EdgeInsets.zero),
      ),
      consumeOutsideTap: true,
      alignmentOffset: Offset(0, 8),
      useRootOverlay: true,
      menuChildren: [
        SizedBox(
          width: 230.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QuickMenuItem(
                topBorderRadius: true,
                focusNode: _firstItemFocusNode,
                title: AppLocalizations.of(context).updateMethods,
                titleStyle: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
                icon: Icon(
                  Icons.refresh,
                  size: 20.sp,
                  color: const Color(0xFF7B7B7B),
                ),
                onTap: () async {
                  // Read providers before awaiting: the fetch can outlive
                  // this widget, and `ref` throws once it is disposed.
                  final flowline = ref.read(flowlineServiceProvider);
                  final settings = ref.read(settingsProvider.notifier);
                  _closeMenu();
                  if (_animationService.shouldAnimate()) {
                    _rotationController.forward().then((_) {
                      _rotationController.reset();
                    });
                  }
                  await flowline.saveFlowline(
                    offlineMode: false,
                    forceUpdate: true,
                  );
                  await settings.updateSettingsBasedOnFlowLine();
                },
              ),
              Divider(
                height: 1.h,
                thickness: 1,
                color: const Color(0x8080808C),
              ),
              QuickMenuItem(
                title: AppLocalizations.of(context).importConfig,
                titleStyle: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
                icon: AppIcons.importConfig(width: 20, height: 20),
                onTap: () {
                  // Read before the picker opens; this widget can be gone by
                  // the time it returns.
                  final flowline = ref.read(flowlineServiceProvider);
                  importFlowlineFile(flowline);
                  _closeMenu();
                },
              ),
            ],
          ),
        ),
      ],
      builder: (context, controller, child) {
        return TvFocusable(
          focusNode: _triggerFocusNode,
          onTap: _toggleMenu,
          borderRadius: BorderRadius.circular(6.r),
          ringOutset: 4,
          child: child!,
        );
      },
      child: SyncMenuLabel(rotation: _rotationAnimation),
    );

    if (Router.maybeOf(context) == null) return menu;
    return BackButtonListener(
      onBackButtonPressed: _handleBackButton,
      child: menu,
    );
  }
}
