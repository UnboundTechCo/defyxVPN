import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_rail.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_stops.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// The config navigator's words, track and thumb. The thumb is dragged to a
/// stop (ConfigNavStops) and let go; on the way onward, and while that move
/// starts, a bubble over it counts the configs or the groups. A tap, or OK
/// on a remote, is the next config and holding OK the next group; screen
/// readers get every move as an action. While a move starts the thumb waits
/// at its stop, spinning; if the core refuses it, the thumb goes home.
class ConfigNavSlider extends StatefulWidget {
  const ConfigNavSlider({
    super.key,
    required this.canGoBack,
    required this.onMove,
    required this.textDirection,
    this.config,
    this.group,
  });

  final bool canGoBack;

  /// What the bubble says on the way to the next config and group.
  final ConfigNavCount? config;
  final ConfigNavCount? group;
  final Future<bool> Function(ConfigMove move) onMove;

  /// The locale's, for the words.
  final TextDirection textDirection;

  static double get height => ConfigNavRail.height;

  @override
  State<ConfigNavSlider> createState() => _ConfigNavSliderState();
}

class _ConfigNavSliderState extends State<ConfigNavSlider>
    with SingleTickerProviderStateMixin {
  static const _flingVelocity = 600.0;

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: ConfigNavStops.home,
  );
  double _travel = 1;
  bool _busy = false;
  bool _dragging = false;

  ConfigNavStops get _stops => ConfigNavStops(canGoBack: widget.canGoBack);

  @override
  void didUpdateWidget(ConfigNavSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_busy && _progress.value < _stops.start) {
      _progress.animateTo(ConfigNavStops.home, curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_busy) return;
    if (!_dragging) setState(() => _dragging = true);
    final delta = (details.primaryDelta ?? 0) / _travel;
    _progress.value = (_progress.value + delta).clamp(_stops.start, 1.0);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_busy) return;
    setState(() => _dragging = false);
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
    await _progress.animateTo(ConfigNavStops.home, curve: Curves.easeOut);
    if (mounted) setState(() => _busy = false);
  }

  /// What the bubble counts now: nothing unless the thumb is past home.
  ConfigNavCount? _count() {
    if (!_dragging && !_busy) return null;
    if (_progress.value <= ConfigNavStops.home) return null;
    return _stops.settle(_progress.value).move == ConfigMove.nextGroup
        ? widget.group
        : widget.config;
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
        borderRadius: BorderRadius.circular(ConfigNavRail.thumbHeight / 2),
        child: GestureDetector(
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: SizedBox(
            height: ConfigNavSlider.height,
            child: LayoutBuilder(builder: _buildRail),
          ),
        ),
      ),
    );
  }

  Widget _buildRail(BuildContext context, BoxConstraints constraints) {
    _travel = (constraints.maxWidth - ConfigNavRail.thumbWidth).clamp(
      1.0,
      double.infinity,
    );
    return ConfigNavRail(
      stops: _stops,
      progress: _progress,
      travel: _travel,
      busy: _busy,
      count: _count,
      textDirection: widget.textDirection,
    );
  }
}
