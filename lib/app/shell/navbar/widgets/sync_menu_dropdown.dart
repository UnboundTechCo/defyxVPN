import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_item.dart';
import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';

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
                  FilePicker.pickFile(
                    type: FileType.custom,
                    allowedExtensions: ['dfx'],
                  ).then((result) async {
                    if (result == null) return;
                    final String content;
                    try {
                      content = await result.xFile.readAsString();
                    } catch (e, stack) {
                      // Android pickers don't always enforce the extension:
                      // a binary file fails to decode as UTF-8. Like a file
                      // that fails verification, it is ignored.
                      debugPrint('Failed to read imported config: $e');
                      CrashReportingService().recordError(
                        e,
                        stack,
                        reason: 'Imported config is not text',
                      );
                      return;
                    }
                    await flowline.saveFlowline(
                      offlineMode: true,
                      flowLine: content,
                    );
                  });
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
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value * 2 * 3.14159,
                child: child,
              );
            },
            child: Icon(
              Icons.cached,
              size: 20.sp,
              color: const Color(0xFFD5FFBA),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            AppLocalizations.of(context).synchronization.toUpperCase(),
            style: TextStyle(
              fontSize: 12.sp,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFD5FFBA),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );

    if (Router.maybeOf(context) == null) return menu;
    return BackButtonListener(
      onBackButtonPressed: _handleBackButton,
      child: menu,
    );
  }
}
