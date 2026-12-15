import 'package:defyx_vpn/core/tv/tv_keyboard_helper.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_parts.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The scrolling notice text. On TV it is a focus stop that Up and Down
/// scroll, so a remote can read all of it.
class PrivacyNoticeBody extends StatelessWidget {
  const PrivacyNoticeBody({
    super.key,
    required this.controller,
    required this.items,
    required this.style,
    required this.onScrollMetrics,
  });

  final ScrollController controller;

  /// One bullet each.
  final List<String> items;
  final TextStyle style;

  /// Sees every scroll; returns whether to stop the notification.
  final bool Function(ScrollMetrics metrics) onScrollMetrics;

  // At either end the key moves focus on.
  KeyEventResult _scrollNotice(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !controller.hasClients) {
      return KeyEventResult.ignored;
    }
    final direction = TvKeyboardHelper.directionOf(event);
    if (direction != TraversalDirection.up &&
        direction != TraversalDirection.down) {
      return KeyEventResult.ignored;
    }
    final position = controller.position;
    final down = direction == TraversalDirection.down;
    final atEnd = down
        ? position.pixels >= position.maxScrollExtent
        : position.pixels <= position.minScrollExtent;
    if (atEnd) return KeyEventResult.ignored;
    final step = position.viewportDimension * 0.6;
    controller.animateTo(
      (position.pixels + (down ? step : -step)).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TvFocusable(
      enabled: TvSupport.isTv,
      autofocus: TvSupport.isTv,
      handleTaps: false,
      onKeyEvent: _scrollNotice,
      borderRadius: BorderRadius.circular(6),
      child: Scrollbar(
        controller: controller,
        // Always shown, so it is clear from the start that there is more.
        thumbVisibility: true,
        thickness: 4,
        radius: const Radius.circular(2),
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => onScrollMetrics(n.metrics),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => onScrollMetrics(n.metrics),
            child: SingleChildScrollView(
              controller: controller,
              // Extra space on the scrollbar side keeps text clear of it.
              padding: EdgeInsetsDirectional.fromSTEB(20, 4, 28, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.privacyNoticeIntro,
                    style: style.copyWith(
                      color: PrivacyNoticeStyle.titleColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 10),
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) SizedBox(height: 10),
                    PrivacyNoticeBullet(items[i], style: style),
                  ],
                  SizedBox(height: 16),
                  Text(l10n.privacyNoticeLocal, style: style),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
