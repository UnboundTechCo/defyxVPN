import 'dart:async';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/measure_size.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_content.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_events.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_link.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tips_parts.dart';
import 'package:defyx_vpn/shared/web_view/open_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The tip box on the main screen. A tip with a link (`url` in api.json,
/// https only) opens it when tapped, and says so under its text.
class TipsSlider extends ConsumerStatefulWidget {
  const TipsSlider({super.key, this.onOpenLink, this.tipEvents});

  /// Opens a tip's link; [openLink] when null. Replaced in tests.
  @visibleForTesting
  final Future<void> Function(String url)? onOpenLink;

  /// Records tips shown and skipped (F1); one for the whole app when null,
  /// so a tip counts once a day however often the card is rebuilt.
  @visibleForTesting
  final TipEvents? tipEvents;

  static final _appTipEvents = TipEvents();

  @override
  ConsumerState<TipsSlider> createState() => _TipsSliderState();
}

class _TipsSliderState extends ConsumerState<TipsSlider> {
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
  // True while the 30-second timer turns the page, so that is not a swipe.
  bool _autoAdvancing = false;
  List<Hint> _tips = const [];

  TipEvents get _events => widget.tipEvents ?? TipsSlider._appTipEvents;

  /// The app's language: MaterialApp's locale follows the language setting.
  String get _language => Localizations.localeOf(context).languageCode;

  @override
  void initState() {
    super.initState();
    _autoAdvance = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_tipCount < 2 || !_pageController.hasClients) return;
      _autoAdvancing = true;
      _pageController
          .animateToPage(
            (_page + 1) % _tipCount,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          )
          .whenComplete(() => _autoAdvancing = false);
    });
  }

  @override
  void dispose() {
    _events.hidden();
    _autoAdvance?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  /// The link [hint] opens when tapped, or null. None on TV: the card is
  /// not a D-pad focus stop, so a remote could never open it.
  String? _linkOf(Hint hint) => TvSupport.isTv ? null : safeTipLink(hint.url);

  Future<void> _openTipLink(Hint hint, String link) async {
    logTipLinkOpened(hint, link, language: _language);
    await (widget.onOpenLink ?? openLink)(link);
  }

  /// The tip at [index] is on screen (after the frame, not during build).
  void _noteShown(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _tips.isEmpty) return;
      _events.showing(_tips[index % _tips.length], _language);
    });
  }

  void _onPageChanged(int page) {
    if (!_autoAdvancing) _events.swipedAway();
    setState(() => _page = page);
    _noteShown(page);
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

    return tipsAsync.when(
      data: (hints) {
        if (hints.isEmpty) {
          return const SizedBox.shrink();
        }

        final tips = hints;

        _tipCount = tips.length;
        _tips = tips;
        final pageIndex = currentPage % tips.length;
        _noteShown(pageIndex);
        final measuredContentHeight = _measuredContentHeights[pageIndex];
        final dynamicHeight = tipsCardHeight(
          measured: measuredContentHeight,
          minHeight: _minHeight.h,
          overhead: _structuralOverhead.h,
          borderWidth: _borderWidth,
        );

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
              const TipsHeader(),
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
                          onPageChanged: _onPageChanged,
                          itemBuilder: (context, index) {
                            final hint = tips[index];
                            final link = _linkOf(hint);
                            final content = OverflowBox(
                              alignment: AlignmentDirectional.topStart,
                              minHeight: 0,
                              maxHeight: double.infinity,
                              child: MeasureSize(
                                onChange: (size) =>
                                    _onContentMeasured(index, size),
                                child: TipContent(
                                  title: hint.title,
                                  message: hint.message,
                                  showLinkCue: link != null,
                                ),
                              ),
                            );
                            if (link == null) return content;
                            return TipLinkTarget(
                              onTap: () => _openTipLink(hint, link),
                              child: content,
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
                child: TipsDots(count: tips.length, current: currentPage),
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
