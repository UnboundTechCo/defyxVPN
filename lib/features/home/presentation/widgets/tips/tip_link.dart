import 'dart:async';

import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Records that the tip [hint] opened [link], in the app's [language]
/// (counted as opened by the Growth Center's tip score, F1).
void logTipLinkOpened(Hint hint, String link, {String? language}) {
  // Firebase keeps at most 100 characters of a value.
  String limit(String value) =>
      value.length > 100 ? value.substring(0, 100) : value;
  unawaited(
    FirebaseAnalyticsService().logEvent(
      name: 'tips_link_opened',
      parameters: {
        'link': limit(link),
        if (hint.campaign != null) 'campaign': limit(hint.campaign!),
        if (language != null) 'language': language,
      },
    ),
  );
}

/// Makes [child] a link that calls [onTap]: a click cursor on desktop and
/// a link to screen readers.
class TipLinkTarget extends StatelessWidget {
  const TipLinkTarget({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      ),
    ),
  );
}

/// "Tap to learn more →" under a tip that opens a link.
class TipLinkCue extends StatelessWidget {
  const TipLinkCue({super.key});

  static const Color _brandYellow = Color(0xFFFFC927);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTouch =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            isTouch ? l10n.adTapToLearnMore : l10n.adClickToLearnMore,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              color: _brandYellow,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: 4.w),
        // Points the other way in right-to-left languages.
        Icon(Icons.arrow_forward_rounded, color: _brandYellow, size: 16.sp),
      ],
    );
  }
}
