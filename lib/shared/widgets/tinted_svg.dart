import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// An SVG asset drawn in one [color]: what
/// `colorFilter: ColorFilter.mode(color, BlendMode.srcIn)` shows, without its
/// cost. flutter_svg draws a picture under a colour filter through an
/// offscreen layer, on every frame anything on screen moves; here the colour
/// is put in while the SVG is read, and drawing it takes no layer. For icons
/// on screens that animate, such as the nav bar over the home screen.
///
/// Each colour is read and cached once, so [color] should be one of a few
/// fixed colours, not an animated one.
class TintedSvg extends StatelessWidget {
  const TintedSvg(
    this.assetName, {
    super.key,
    required this.color,
    this.width,
    this.height,
  });

  final String assetName;
  final Color color;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    assetName,
    width: width,
    height: height,
    colorMapper: SvgTint(color),
    excludeFromSemantics: true,
  );
}

/// Replaces every colour in an SVG with [color], keeping each part's own
/// transparency.
class SvgTint extends ColorMapper {
  const SvgTint(this.color);

  final Color color;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color original,
  ) => color.withValues(alpha: color.a * original.a);

  // Part of flutter_svg's cache key: equal tints share one parsed picture.
  @override
  bool operator ==(Object other) => other is SvgTint && other.color == color;

  @override
  int get hashCode => color.hashCode;
}
