import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_screen/diagnostics_experiments_row.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_screen/settings_cards_slider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_screen/settings_groups_list.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_screen/settings_header.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final ScrollController _scrollController;
  bool _isMiddleMouseScrolling = false;
  Offset _middleMouseStartPosition = Offset.zero;
  bool _hasAppliedLocalization = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Apply localization once when context is available
    if (!_hasAppliedLocalization && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(settingsProvider.notifier).applyLocalization(context);
          _hasAppliedLocalization = true;
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    // Middle mouse button (button index 4 or kMiddleMouseButton)
    if (event.buttons == kMiddleMouseButton) {
      setState(() {
        _isMiddleMouseScrolling = true;
        _middleMouseStartPosition = event.position;
      });
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    if (_isMiddleMouseScrolling) {
      setState(() {
        _isMiddleMouseScrolling = false;
      });
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (_isMiddleMouseScrolling) {
      final double deltaY = event.position.dy - _middleMouseStartPosition.dy;
      final double targetOffset = _scrollController.offset + deltaY * 0.1;

      _scrollController.animateTo(
        targetOffset.clamp(
          _scrollController.position.minScrollExtent,
          _scrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 50),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionStateProvider);

    // Re-resolve group/item titles whenever the active language changes,
    // not just on first mount (Localizations updates after this frame commits)
    ref.listen(languageProvider, (previous, next) {
      if (previous != null &&
          (previous.language != next.language ||
              previous.isAutoDetect != next.isAutoDetect)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(settingsProvider.notifier).applyLocalization(context);
          }
        });
      }
    });

    return MainScreenBackground(
      tone: connectionState.status.backgroundTone,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SizedBox(
              height: double.infinity,
              child: Listener(
                onPointerDown: _onPointerDown,
                onPointerUp: _onPointerUp,
                onPointerMove: _onPointerMove,
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: false,
                  thickness: 6.0,
                  radius: const Radius.circular(8.0),
                  interactive: true,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.stylus,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: 45.h),
                              const SettingsHeader(),
                              SizedBox(height: 30.h),
                              const SettingsCardsSlider(),
                              SizedBox(height: 30.h),
                              const SettingsGroupsList(),
                              SizedBox(height: 8.h),
                              const DiagnosticsExperimentsRow(),
                              SizedBox(
                                height:
                                    NavBarMetrics.coveredHeight(context) + 48.h,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
