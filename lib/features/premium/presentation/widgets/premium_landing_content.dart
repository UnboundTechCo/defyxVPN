import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_entrance.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_landing_parts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the Premium page says, top to bottom (Figma "NavMenu v2 -
/// Premium"): the × and the title, the lock, "UNLOCK / More Possibilities",
/// the description and the features. With [hasPremium] it says that Premium
/// is active instead. It scrolls under the pinned button. When the page
/// opens the lock grows into place and the words rise in, one after another.
class PremiumLandingContent extends StatelessWidget {
  const PremiumLandingContent({
    super.key,
    required this.onClose,
    this.scroll,
    this.hasPremium = false,
  });

  final VoidCallback onClose;

  /// The page's scroll position, which fades the × out.
  final ScrollController? scroll;
  final bool hasPremium;

  static const lockImagePath = 'assets/images/premium_lock.png';

  /// The lock's height in pixels when decoded, for [pixels] on screen. The
  /// picture is 1024 px square, four times what it usually shows: decoded at
  /// its full size it took 4 MB, and more again on the GPU. Rounded up to
  /// 128 px steps, so resizing the window decodes it a few times, not at
  /// every size; never more than the picture has.
  static int decodeHeight(double pixels) =>
      ((pixels / 128).ceil() * 128).clamp(128, 1024);

  static const _headlineColor = Color(0xFFB1FCC1);
  static const _descriptionColor = Color(0xFFC0C0C0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final features = [
      l10n.premiumFeatureFewerDrops,
      l10n.premiumFeatureDedicatedServers,
      l10n.premiumFeatureChooseLocation,
      l10n.premiumFeatureSeveralDevices,
      l10n.premiumFeatureAdFree,
      if (AppFeatures.assistant) ...[
        l10n.premiumFeatureAiAssistant,
        l10n.premiumFeatureSupportTickets,
      ],
    ];
    TextStyle headline(Color color, FontWeight weight) => TextStyle(
      color: color,
      fontSize: 30.sp,
      fontWeight: weight,
      height: 1.2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumLandingHeader(
          title: l10n.premiumTitle,
          onClose: onClose,
          scroll: scroll,
        ),
        SizedBox(height: 27.h),
        // The picture has room around the lock, which shows about 190 tall.
        PremiumEntrance(
          rise: 0,
          scale: 0.88,
          child: Center(
            child: SizedBox(
              height: 256.h,
              child: Image.asset(
                lockImagePath,
                fit: BoxFit.contain,
                cacheHeight: decodeHeight(
                  256.h * MediaQuery.devicePixelRatioOf(context),
                ),
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        SizedBox(height: 45.h),
        PremiumEntrance(
          order: 1,
          child: Text(
            hasPremium
                ? l10n.premiumLandingHeadlineActive
                : l10n.premiumLandingHeadline,
            style: headline(_headlineColor, FontWeight.w700),
          ),
        ),
        PremiumEntrance(
          order: 2,
          child: Text(
            l10n.premiumLandingSubheadline,
            style: headline(Colors.white, FontWeight.w300),
          ),
        ),
        SizedBox(height: 14.h),
        PremiumEntrance(
          order: 3,
          child: Text(
            _description(l10n),
            style: TextStyle(
              color: _descriptionColor,
              fontSize: 16.sp,
              height: 1.35,
            ),
          ),
        ),
        SizedBox(height: 22.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: [
            for (final (i, feature) in features.indexed)
              PremiumEntrance(
                order: 4 + i,
                rise: 8,
                child: PremiumFeatureBadge(label: feature),
              ),
          ],
        ),
      ],
    );
  }

  String _description(AppLocalizations l10n) =>
      switch ((hasPremium, AppFeatures.assistant)) {
        (true, true) => l10n.premiumLandingDescriptionActive,
        (true, false) => l10n.premiumLandingDescriptionActiveNoAssistant,
        (false, true) => l10n.premiumLandingDescription,
        (false, false) => l10n.premiumLandingDescriptionNoAssistant,
      };
}
