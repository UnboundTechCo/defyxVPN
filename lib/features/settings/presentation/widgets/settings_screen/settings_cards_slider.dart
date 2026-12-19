import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_donate_widget.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_premium_widget.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_training_widget.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_screen/horizontal_visibility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The premium, donate and training cards in a horizontal scroll. Tapping a
/// card that is mostly out of view scrolls it into view instead of opening
/// it.
class SettingsCardsSlider extends ConsumerStatefulWidget {
  const SettingsCardsSlider({super.key});

  @override
  ConsumerState<SettingsCardsSlider> createState() =>
      _SettingsCardsSliderState();
}

class _SettingsCardsSliderState extends ConsumerState<SettingsCardsSlider> {
  final ScrollController _controller = ScrollController();
  final GlobalKey _premiumWidgetKey = GlobalKey();
  final GlobalKey _donateWidgetKey = GlobalKey();
  final GlobalKey _trainingWidgetKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  HorizontalVisibility? _visibilityOf(GlobalKey key) {
    final RenderBox? renderBox =
        key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;
    return HorizontalVisibility(
      left: renderBox.localToGlobal(Offset.zero).dx,
      width: renderBox.size.width,
      scrollOffset: _controller.offset,
      viewportWidth: _controller.position.viewportDimension,
    );
  }

  bool _isWidgetVisible(GlobalKey key) {
    try {
      return _visibilityOf(key)?.isCenterVisible ?? true;
    } catch (e) {
      return true;
    }
  }

  void _scrollToShowWidget(GlobalKey key) {
    try {
      final visibility = _visibilityOf(key);
      if (visibility == null) return;
      _controller.animateTo(
        visibility.centeringOffset.clamp(
          _controller.position.minScrollExtent,
          _controller.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } catch (e) {
      AppLog.error('[Scroll] Error: $e');
    }
  }

  /// Whether a tap on the card [key] may open it; scrolls it into view when
  /// not.
  bool _handleTap(GlobalKey key) {
    if (_isWidgetVisible(key)) return true;
    _scrollToShowWidget(key);
    return false;
  }

  bool _handlePremiumWidgetTap() {
    if (Platform.isIOS) return true;
    return _handleTap(_premiumWidgetKey);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerMove: (event) {},
      onPointerSignal: (event) {},
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          return false;
        },
        child: SingleChildScrollView(
          controller: _controller,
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
                      onTapBefore: () => _handleTap(_donateWidgetKey),
                    ),
                  ),
                ],
                SizedBox(width: 15.w),
                Container(
                  key: _trainingWidgetKey,
                  child: SettingsTrainingWidget(
                    ref: ref,
                    shouldExecuteAction: true,
                    onTapBefore: () => _handleTap(_trainingWidgetKey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
