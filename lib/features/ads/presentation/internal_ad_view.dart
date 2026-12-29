import 'dart:ui' show ImageFilter;

import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:defyx_vpn/features/ads/presentation/ad_click_cue.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

/// Renders one of our own (in-house) ads inside the ad box.
///
/// The whole picture is always visible: it is scaled to fit the box and any
/// space left over is filled with a blurred copy of the same picture, so
/// banners of any aspect ratio look intentional instead of cropped.
///
/// Once the picture is on screen, an [AdClickCue] hangs from the top edge and
/// points down at it. The cue is for in-house ads only: AdMob's policies
/// forbid drawing attention to Google ads with arrows or "click" prompts.
class InternalAdView extends StatelessWidget {
  final String imageUrl;
  final VoidCallback onTap;
  final void Function(Object error) onImageError;
  final Color backgroundColor;

  const InternalAdView({
    super.key,
    required this.imageUrl,
    required this.onTap,
    required this.onImageError,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).spokenAd,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: backgroundColor),
            // Backdrop for the letterbox bars. Same URL as the picture below, so
            // the image cache serves both from a single download.
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Image.network(
                excludeFromSemantics: true,
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
            Image.network(
              excludeFromSemantics: true,
              imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.contain,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                final shown = frame != null || wasSynchronouslyLoaded;
                if (!shown || TvSupport.isTv) return child;
                // Remotes cannot reach the ad (it is excluded from D-pad
                // focus), so the cue is only shown where it can be acted on.
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
                    // Own layer, so the bobbing arrow does not repaint the
                    // blurred backdrop every frame.
                    const Align(
                      alignment: Alignment.topCenter,
                      child: RepaintBoundary(child: AdClickCue()),
                    ),
                  ],
                );
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;

                // Spinner on the ad box colour, so the box does not blink.
                return Container(
                  color: backgroundColor,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                      color: Colors.green,
                      strokeWidth: 2.0,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                onImageError(error);
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
