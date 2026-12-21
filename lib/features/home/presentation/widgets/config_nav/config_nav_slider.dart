import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_labels.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_parts.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The config navigator's words, track and thumb. The thumb is dragged to a
/// stop (ConfigNavStops) and let go. A tap, or OK on a remote, is the next
/// config and holding OK the next group; screen readers get every move as
/// an action. While a move starts the thumb waits at its stop, spinning; if
/// the core refuses it, the thumb goes home.
class ConfigNavSlider extends StatefulWidget {
  const ConfigNavSlider({
    super.key,
    required this.canGoBack,
    required this.onMove,
    required this.textDirection,
  });

  final bool canGoBack;
  final Future<bool> Function(ConfigMove move) onMove;

  /// The locale's, for the words.
  final TextDirection textDirection;

  static double get height => 52.r;

  @override
  State<ConfigNavSlider> createState() => _ConfigNavSliderState();
}

class _ConfigNavSliderState extends State<ConfigNavSlider>
    with SingleTickerProviderStateMixin {
  static const _flingVelocity = 600.0;

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: _stops.home,
  );
  double _travel = 1;
  bool _busy = false;

  ConfigNavStops get _stops => ConfigNavStops(canGoBack: widget.canGoBack);
  double get _thumbWidth => 64.r;
  double get _thumbHeight => 26.r;
  double get _trackCenter => 31.r;

  @override
  void didUpdateWidget(ConfigNavSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.canGoBack != widget.canGoBack && !_busy) {
      _progress.animateTo(_stops.home, curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_busy) return;
    final delta = (details.primaryDelta ?? 0) / _travel;
    _progress.value = (_progress.value + delta).clamp(0.0, 1.0);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_busy) return;
    final velocity = details.primaryVelocity ?? 0;
    final fling = velocity.abs() > _flingVelocity ? velocity.sign.toInt() : 0;
    final stop = _stops.settle(_progress.value, fling: fling);
    final move = stop.move;
    if (move == null) {
      _progress.animateTo(stop.at, curve: Curves.easeOut);
    } else {
      _make(move);
    }
  }

  Future<void> _make(ConfigMove move) async {
    final stop = _stops.stopOf(move);
    if (_busy || stop == null) return;
    setState(() => _busy = true);
    await _progress.animateTo(stop, curve: Curves.easeOut);
    final moving = await widget.onMove(move);
    if (!mounted || moving) return;
    await _progress.animateTo(_stops.home, curve: Curves.easeOut);
    if (mounted) setState(() => _busy = false);
  }

  static String _name(AppLocalizations l10n, ConfigMove move) => switch (move) {
    ConfigMove.nextConfig => l10n.configNavNextConfig,
    ConfigMove.previousConfig => l10n.configNavPreviousConfig,
    ConfigMove.nextGroup => l10n.configNavNextGroup,
    ConfigMove.previousGroup => l10n.configNavPreviousGroup,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      enabled: !_busy,
      label: _name(l10n, ConfigMove.nextConfig),
      onTap: _busy ? null : () => _make(ConfigMove.nextConfig),
      customSemanticsActions: _busy
          ? null
          : {
              for (final move in _stops.moves)
                if (move != ConfigMove.nextConfig)
                  CustomSemanticsAction(label: _name(l10n, move)): () =>
                      _make(move),
            },
      excludeSemantics: true,
      // Focusable while busy too, so a remote keeps its place when a move
      // is refused; _make ignores presses until then.
      child: TvFocusable(
        onTap: () => _make(ConfigMove.nextConfig),
        onSelectLongPress: () => _make(ConfigMove.nextGroup),
        borderRadius: BorderRadius.circular(_thumbHeight / 2),
        child: GestureDetector(
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: SizedBox(
            height: ConfigNavSlider.height,
            child: LayoutBuilder(builder: _buildTrack),
          ),
        ),
      ),
    );
  }

  Widget _buildTrack(BuildContext context, BoxConstraints constraints) {
    _travel = (constraints.maxWidth - _thumbWidth).clamp(1.0, double.infinity);
    return Stack(
      children: [
        // Clear of the thumb's top (18), which passes under the words.
        Positioned(
          top: 7.r,
          left: 0,
          right: 0,
          child: ConfigNavLabels(
            canGoBack: widget.canGoBack,
            textDirection: widget.textDirection,
          ),
        ),
        Positioned(
          top: _trackCenter - 3.r,
          left: 0,
          right: 0,
          child: ConfigNavTrack(canGoBack: widget.canGoBack),
        ),
        AnimatedBuilder(
          animation: _progress,
          builder: (context, child) => Positioned(
            left: _progress.value * _travel,
            top: _trackCenter - _thumbHeight / 2,
            child: child!,
          ),
          child: ConfigNavThumb(
            width: _thumbWidth,
            height: _thumbHeight,
            canGoBack: widget.canGoBack,
            busy: _busy,
          ),
        ),
      ],
    );
  }
}
