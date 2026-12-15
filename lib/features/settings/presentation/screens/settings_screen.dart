import 'dart:io';

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_donate_widget.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_premium_widget.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_training_widget.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group_widget.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics_experiments_dialog.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final ScrollController _scrollController;
  late final ScrollController _horizontalSliderScrollController;
  final GlobalKey _premiumWidgetKey = GlobalKey();
  final GlobalKey _donateWidgetKey = GlobalKey();
  final GlobalKey _trainingWidgetKey = GlobalKey();
  bool _isMiddleMouseScrolling = false;
  Offset _middleMouseStartPosition = Offset.zero;
  bool _hasAppliedLocalization = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _horizontalSliderScrollController = ScrollController();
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
    _horizontalSliderScrollController.dispose();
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

  bool _isWidgetVisibleInHorizontalScroll(GlobalKey key) {
    try {
      final RenderBox? renderBox =
          key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null) {
        return true;
      }

      final size = renderBox.size;
      final offset = renderBox.localToGlobal(Offset.zero);

      // Get the scroll position
      final scrollOffset = _horizontalSliderScrollController.offset;

      // The widget's center in content coordinates
      final widgetCenterInContent = offset.dx + scrollOffset + (size.width / 2);

      // Get the viewport bounds
      final viewportLeft = scrollOffset;
      final viewportRight = scrollOffset +
          _horizontalSliderScrollController.position.viewportDimension;

      // Check if widget's CENTER is within viewport (more lenient, allows partial visibility)
      final isVisible = widgetCenterInContent >= viewportLeft &&
          widgetCenterInContent <= viewportRight;

      return isVisible;
    } catch (e) {
      return true;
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
                              _buildHeaderSection(),
                              SizedBox(height: 30.h),
                              _buildSliderSection(),
                              SizedBox(height: 30.h),
                              _buildSettingsContent(ref, context),
                              SizedBox(height: 8.h),
                              _buildDiagnosticsExperimentsRow(context),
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

  Widget _buildHeaderSection() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: l10n.headerTitleFirst,
                      style: TextStyle(
                        fontSize: 35.sp,
                        fontFamily: AppTheme.fontFamily,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFFC927),
                      ),
                    ),
                    TextSpan(
                      text: l10n.headerTitleRest,
                      style: TextStyle(
                        fontSize: 32.sp,
                        fontFamily: AppTheme.fontFamily,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFFFC927),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  return Text(
                    l10n.statusIs,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: AppTheme.statusHeadlineFontSize.sp,
                      fontFamily: AppTheme.fontFamily,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Text(
              l10n.statusYoursToShape,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontSize: AppTheme.statusHeadlineFontSize.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                height: 1.1,
              ),
            );
          },
        ),
      ],
    );
  }

  void _scrollToShowWidget(GlobalKey key) {
    try {
      final RenderBox? renderBox =
          key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null) {
        return;
      }

      final size = renderBox.size;
      final offset = renderBox.localToGlobal(Offset.zero);
      final scrollOffset = _horizontalSliderScrollController.offset;
      final viewportWidth =
          _horizontalSliderScrollController.position.viewportDimension;

      // Widget's position in content coordinates
      final widgetLeftInContent = offset.dx + scrollOffset;
      final widgetCenterInContent = widgetLeftInContent + (size.width / 2);

      // Calculate scroll offset to center the widget
      final newScrollOffset = widgetCenterInContent - (viewportWidth / 2);

      _horizontalSliderScrollController.animateTo(
        newScrollOffset.clamp(
          _horizontalSliderScrollController.position.minScrollExtent,
          _horizontalSliderScrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } catch (e) {
      debugPrint('[Scroll] Error: $e');
    }
  }

  bool _handlePremiumWidgetTap() {
    if (Platform.isIOS) return true;
    if (_isWidgetVisibleInHorizontalScroll(_premiumWidgetKey)) {
      return true;
    } else {
      if (Platform.isIOS) {
        return true;
      }
      _scrollToShowWidget(_premiumWidgetKey);
      return false;
    }
  }

  bool _handleDonateWidgetTap() {
    if (_isWidgetVisibleInHorizontalScroll(_donateWidgetKey)) {
      return true;
    } else {
      _scrollToShowWidget(_donateWidgetKey);
      return false;
    }
  }

  bool _handleTrainingWidgetTap() {
    if (_isWidgetVisibleInHorizontalScroll(_trainingWidgetKey)) {
      return true;
    } else {
      _scrollToShowWidget(_trainingWidgetKey);
      return false;
    }
  }

  Widget _buildSliderSection() {
    return Listener(
      onPointerMove: (event) {},
      onPointerSignal: (event) {},
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          return false;
        },
        child: SingleChildScrollView(
          controller: _horizontalSliderScrollController,
          scrollDirection: Axis.horizontal,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  key: _premiumWidgetKey,
                  child: SettingsPremiumWidget(
                    ref: ref,
                    shouldExecuteAction: true,
                    onTapBefore: _handlePremiumWidgetTap,
                    // First control on the page gets focus on TV.
                    autofocus: TvSupport.isTv,
                  ),
                ),
                if (!Platform.isIOS && !Platform.isMacOS) ...[
                  SizedBox(width: 15.w),
                  Container(
                    key: _donateWidgetKey,
                    child: SettingsDonateWidget(
                      ref: ref,
                      shouldExecuteAction: true,
                      onTapBefore: _handleDonateWidgetTap,
                    ),
                  ),
                ],
                SizedBox(width: 15.w),
                Container(
                  key: _trainingWidgetKey,
                  child: SettingsTrainingWidget(
                    ref: ref,
                    shouldExecuteAction: true,
                    onTapBefore: _handleTrainingWidgetTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsContent(WidgetRef ref, BuildContext context) {
    final settingsState = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final splitTunnelMode = ref.watch(
      splitTunnelProvider.select((config) => config.mode),
    );
    final groups = settingsState.groupList
        .map((group) => _withSplitTunnelSubtitle(group, splitTunnelMode))
        .map(_withoutAutoReconnect)
        .toList();
    return Column(
      children: groups
          .map(
            (group) => SettingsGroupWidget(
              key: ValueKey(group.id),
              group: group,
              showSeparators: true,
              onToggle: (groupId, itemId) {
                settingsNotifier.toggleSetting(groupId, itemId, context);
              },
              onReorderBlocks: group.isDraggable
                  ? (blocks, oldIndex, newIndex) {
                      settingsNotifier.reorderBlocks(
                        group.id,
                        blocks,
                        oldIndex,
                        newIndex,
                      );
                    }
                  : null,
              onTogglePlan: (planId) {
                settingsNotifier.togglePlan(group.id, planId, context);
              },
              onExpandedChange: (key, expanded) {
                settingsNotifier.setExpanded(group.id, key, expanded);
              },
              onReset: group.id == SettingsGroupId.connectionMethod
                  ? () {
                      settingsNotifier.resetGroupToDefault(
                        group.id,
                        context: context,
                      );
                    }
                  : null,
              onNavigate: (route) => context.push(route),
            ),
          )
          .toList(),
    );
  }

  SettingsGroup _withSplitTunnelSubtitle(
    SettingsGroup group,
    SplitTunnelMode mode,
  ) {
    if (group.id != SettingsGroupId.trafficControl) return group;

    final l10n = AppLocalizations.of(context);
    final subtitle = switch (mode) {
      SplitTunnelMode.off => l10n.splitTunnelModeOff,
      SplitTunnelMode.excludeSelected => l10n.settingsExcluded,
      SplitTunnelMode.onlySelected => l10n.settingsIncluded,
    };
    return group.copyWith(
      items: [
        for (final item in group.items)
          item.id == SettingsItemId.splitTunnel
              ? item.copyWith(subtitle: subtitle)
              : item,
      ],
    );
  }

  // Auto Reconnect is saved with this group but toggled from the
  // Diagnostics & Experiments dialog.
  SettingsGroup _withoutAutoReconnect(SettingsGroup group) {
    if (group.id != SettingsGroupId.trafficControl) return group;
    return group.copyWith(
      items: [
        for (final item in group.items)
          if (item.id != SettingsItemId.healthCheck) item,
      ],
    );
  }

  Widget _buildDiagnosticsExperimentsRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TvFocusable(
      onTap: () => DiagnosticsExperimentsDialog.show(context),
      borderRadius: BorderRadius.circular(6.r),
      ringOutset: 4,
      child: Row(
        children: [
          Icon(Icons.science_outlined, size: 16.sp, color: Colors.grey[400]),
          SizedBox(width: 8.w),
          Text(
            l10n.settingsDiagnosticsExperiments.toUpperCase(),
            style: TextStyle(
              fontSize: 13.sp,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w400,
              color: Colors.grey[400],
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
