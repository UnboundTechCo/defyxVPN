import 'dart:ui' show lerpDouble;

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Where the parts of a collapsing page header are, from expanded (0: the
/// title under the chevron) to collapsed (1: the title beside it).
class CollapsingHeaderMetrics {
  const CollapsingHeaderMetrics._({
    required this.titleStyle,
    required this.titleHeight,
  });

  factory CollapsingHeaderMetrics.of(BuildContext context, String title) {
    final style = DefaultTextStyle.of(context).style.merge(
      TextStyle(
        fontSize: AppTheme.statusHeadlineFontSize.sp,
        fontFamily: AppTheme.fontFamily,
        fontWeight: FontWeight.w400,
        color: Colors.white,
      ),
    );
    final painter = TextPainter(
      text: TextSpan(text: title, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return CollapsingHeaderMetrics._(titleStyle: style, titleHeight: height);
  }

  static const double _collapsedTitleScale = 0.75;

  /// How far into the chevron's icon its glyph starts.
  static const double _glyphInsetRatio = 0.36;

  final TextStyle titleStyle;
  final double titleHeight;

  double get side => 24.w;
  double get backIconSize => 38.sp;
  double get backPadding => 8.r;
  double get _backExtent => backIconSize + 2 * backPadding;
  double get _expandedTop => 37.h;
  double get _collapsedTop => 2.h;

  double get expandedExtent => _expandedTop + _backExtent + titleHeight;
  double get collapsedExtent => _backExtent + 2 * _collapsedTop;

  /// How far the page scrolls until the header is collapsed.
  double get collapseDistance => expandedExtent - collapsedExtent;

  /// Lines the chevron's glyph up with the page's start edge.
  double get backStart => side - backPadding - backIconSize * _glyphInsetRatio;

  double backTop(double t) => lerpDouble(_expandedTop, _collapsedTop, t)!;

  double titleScale(double t) => lerpDouble(1, _collapsedTitleScale, t)!;

  double titleStart(double t) => lerpDouble(side, backStart + _backExtent, t)!;

  double titleTop(double t) => lerpDouble(
    _expandedTop + _backExtent,
    (collapsedExtent - titleHeight * _collapsedTitleScale) / 2,
    t,
  )!;
}
