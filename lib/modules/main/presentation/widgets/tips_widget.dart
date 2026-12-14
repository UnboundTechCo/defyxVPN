import 'dart:async';
import 'package:defyx_vpn/common/dtos/hint.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/providers/hints_provider.dart';
import 'package:defyx_vpn/shared/services/firebase_analytics_service.dart';
import 'package:defyx_vpn/shared/tv/tv_support.dart';
import 'package:defyx_vpn/shared/utils/open_link.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Reports the real, unconstrained size of [child] after every layout pass.
// Manually estimating text height (via TextPainter) proved unreliable across
// languages/fonts (line-height metrics differ per font, mixed-script bidi
// text can wrap differently than a plain LTR measurement predicts); actually
// measuring the on-screen content is the only way to size the card exactly
// right regardless of language.
class _MeasureSize extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onChange;

  const _MeasureSize({required this.onChange, required Widget super.child});

  @override
  _MeasureSizeRenderObject createRenderObject(BuildContext context) =>
      _MeasureSizeRenderObject(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    _MeasureSizeRenderObject renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

class _MeasureSizeRenderObject extends RenderProxyBox {
  ValueChanged<Size> onChange;
  Size? _oldSize;

  _MeasureSizeRenderObject(this.onChange);

  @override
  void performLayout() {
    super.performLayout();
    if (size != _oldSize) {
      _oldSize = size;
      final callback = onChange;
      final newSize = size;
      WidgetsBinding.instance.addPostFrameCallback((_) => callback(newSize));
    }
  }
}

/// The tip box on the main screen. A tip with a link (`url` in api.json,
/// https only) opens it when tapped, and says so under its text.
class TipsSlider extends ConsumerStatefulWidget {
  const TipsSlider({super.key, this.onOpenLink});

  /// Opens a tip's link; [openLink] when null. Replaced in tests.
  @visibleForTesting
  final Future<void> Function(String url)? onOpenLink;

  @override
  ConsumerState<TipsSlider> createState() => _TipsSliderState();
}

class _TipsSliderState extends ConsumerState<TipsSlider> {
  static const int _maxMessageLines = 6;
  static const double _minHeight = 120.0;
  // AnimatedContainer padding (top 15 + bottom 20) plus the content
  // column's top padding (40) that sits above the measured title/message
  // block. These are plain layout constants, not language-dependent, so
  // they're safe to hardcode - only the text block itself needs measuring.
  static const double _structuralOverhead = 75.0;
  // The card's border; Container adds it inside the height, on top of the
  // padding, so it counts too (leaving it out clipped the last line).
  static const double _borderWidth = 1;

  final Map<int, double> _measuredContentHeights = {};

  // The page state lives and dies with the card, so the page shown, the dots
  // and the height always agree. (Kept app-wide, it survived the card being
  // rebuilt - e.g. on disconnect - while the new PageView started at the
  // first tip, so the card was sized for another tip and cut text off.)
  final PageController _pageController = PageController();
  int _page = 0;
  int _tipCount = 0;
  Timer? _autoAdvance;

  @override
  void initState() {
    super.initState();
    _autoAdvance = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_tipCount < 2 || !_pageController.hasClients) return;
      _pageController.animateToPage(
        (_page + 1) % _tipCount,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoAdvance?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  /// The link [hint] opens when tapped, or null. None on TV: the card is
  /// not a D-pad focus stop, so a remote could never open it.
  String? _linkOf(Hint hint) => TvSupport.isTv ? null : safeTipLink(hint.url);

  Future<void> _openTipLink(Hint hint, String link) async {
    // Firebase keeps at most 100 characters of a value.
    String limit(String value) =>
        value.length > 100 ? value.substring(0, 100) : value;
    unawaited(
      FirebaseAnalyticsService().logEvent(
        name: 'tips_link_opened',
        parameters: {
          'link': limit(link),
          if (hint.campaign != null) 'campaign': limit(hint.campaign!),
        },
      ),
    );
    await (widget.onOpenLink ?? openLink)(link);
  }

  void _onContentMeasured(int index, Size size) {
    if (!mounted) return;
    if (_measuredContentHeights[index] != size.height) {
      setState(() {
        _measuredContentHeights[index] = size.height;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipsAsync = ref.watch(selectedHintsProvider);
    final currentPage = _page;
    final l10n = AppLocalizations.of(context);

    return tipsAsync.when(
      data: (hints) {
        if (hints.isEmpty) {
          return const SizedBox.shrink();
        }

        final tips = hints;

        _tipCount = tips.length;
        final pageIndex = currentPage % tips.length;
        final measuredContentHeight = _measuredContentHeights[pageIndex];
        final dynamicHeight = measuredContentHeight == null
            ? _minHeight.h
            : (measuredContentHeight + _structuralOverhead.h + 2 * _borderWidth)
                  .clamp(_minHeight.h, double.infinity);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.only(
            left: 25.w,
            right: 25.w,
            top: 15.h,
            bottom: 20.h,
          ),
          height: dynamicHeight,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.56),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.33),
              width: _borderWidth,
            ),
          ),
          child: Stack(
            children: [
              // Main content
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TIPS icon and text
                  Image.asset(
                    'assets/icons/messages.png',
                    width: 33.w,
                    height: 33.h,
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    l10n.tips,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(top: 40.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sliding content
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: {
                            PointerDeviceKind.touch,
                            PointerDeviceKind.mouse,
                          },
                        ),
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: tips.length,
                          onPageChanged: (page) {
                            setState(() => _page = page);
                          },
                          itemBuilder: (context, index) {
                            final hint = tips[index];
                            final title = hint.title;
                            final message = hint.message;
                            final link = _linkOf(hint);

                            final content = OverflowBox(
                              alignment: AlignmentDirectional.topStart,
                              minHeight: 0,
                              maxHeight: double.infinity,
                              child: _MeasureSize(
                                onChange: (size) =>
                                    _onContentMeasured(index, size),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (title != null && title.isNotEmpty)
                                      Text(
                                        title,
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          color: Colors.white,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    if (title != null && title.isNotEmpty)
                                      SizedBox(height: 8.h),
                                    Text(
                                      message,
                                      textAlign: TextAlign.start,
                                      maxLines: _maxMessageLines,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        color: Colors.white70,
                                        fontSize: 15.sp,
                                        height: 1.3,
                                      ),
                                    ),
                                    if (link != null) ...[
                                      SizedBox(height: 8.h),
                                      const _TipLinkCue(),
                                    ],
                                  ],
                                ),
                              ),
                            );
                            if (link == null) return content;
                            return Semantics(
                              link: true,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _openTipLink(hint, link),
                                  child: content,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Dot indicators at top right
              PositionedDirectional(
                top: 15.h,
                end: 0,
                child: Row(
                  children: List.generate(
                    tips.length,
                    (index) => Container(
                      margin: EdgeInsetsDirectional.only(start: 4.w),
                      width: index == currentPage ? 16.w : 6.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: index == currentPage
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

/// "Tap to learn more →" under a tip that opens a link.
class _TipLinkCue extends StatelessWidget {
  const _TipLinkCue();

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
