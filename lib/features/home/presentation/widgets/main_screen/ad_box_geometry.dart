/// Where the main screen's ad box goes, in the coordinates of the page under
/// the status bar.
///
/// It hangs just below the shield, at the same spot in every state, so the
/// page never has to move. (It used to follow the header, which grows by
/// the flag/ping row once connected, and the page scrolled to keep it
/// above the nav bar.) On short screens it shrinks, and only past that
/// rises, to stay clear of the nav bar.
///
/// Every length is already scaled to the screen: [gap] is the space under
/// the shield and, unless [bottomGap] is given, over the nav bar;
/// [fullHeight] and [minHeight] are the box's largest and smallest height.
({double top, double height}) adBoxGeometry({
  required double shieldTip,
  required double shieldSize,
  required double screenHeight,
  required double topPadding,
  required double navBarCovered,
  required double gap,
  required double fullHeight,
  required double minHeight,
  double? bottomGap,
}) {
  final preferredTop = shieldTip + gap;
  final bottomLimit =
      screenHeight - topPadding - navBarCovered - (bottomGap ?? gap);
  // Shrink first: the AdMob card appears just as the user taps the shield
  // (to connect), so it shouldn't sit over the shield. The AdMob card
  // (DefyxNativeAdFactory, Android and iOS) and the in-house pictures fit
  // any height.
  final height = (bottomLimit - preferredTop).clamp(minHeight, fullHeight);
  // Rise to clear the nav bar, but never over more than the bottom quarter
  // of the shield.
  final top = (bottomLimit - height).clamp(
    shieldTip - shieldSize / 4,
    preferredTop,
  );
  return (top: top, height: height);
}
