import 'package:defyx_vpn/features/home/presentation/widgets/next_config/next_config_parts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "Slide to go to the next config": a thumb dragged (or, on TV, a tap)
/// to the end calls [onNext]; it springs back when that returns false.
class NextConfigSlider extends StatefulWidget {
  const NextConfigSlider({super.key, required this.onNext});

  final Future<bool> Function() onNext;

  static double get height => 32.r;

  @override
  State<NextConfigSlider> createState() => _NextConfigSliderState();
}

class _NextConfigSliderState extends State<NextConfigSlider>
    with SingleTickerProviderStateMixin {
  static const _completeAt = 0.7;
  static const _flingVelocity = 600.0;

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  double _travel = 1;
  bool _busy = false;

  double get _inset => 4.r;
  double get _thumbWidth => 58.r;
  double get _radius => NextConfigSlider.height / 2;

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  double get _towardEnd =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  void _onDragUpdate(DragUpdateDetails details) {
    if (_busy) return;
    final delta = (details.primaryDelta ?? 0) * _towardEnd / _travel;
    _progress.value = (_progress.value + delta).clamp(0.0, 1.0);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_busy) return;
    final velocity = (details.primaryVelocity ?? 0) * _towardEnd;
    if (_progress.value >= _completeAt || velocity > _flingVelocity) {
      _complete();
    } else {
      _progress.animateBack(0, curve: Curves.easeOut);
    }
  }

  Future<void> _complete() async {
    if (_busy) return;
    setState(() => _busy = true);
    await _progress.animateTo(1, curve: Curves.easeOut);
    final switching = await widget.onNext();
    if (!mounted || switching) return;
    await _progress.animateBack(0, curve: Curves.easeOut);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = l10n.nextConfigAction;
    final label = l10n.nextConfig(action);

    return Semantics(
      button: true,
      enabled: !_busy,
      label: label,
      onTap: _busy ? null : _complete,
      excludeSemantics: true,
      child: TvFocusable(
        enabled: !_busy,
        onTap: _complete,
        borderRadius: BorderRadius.circular(_radius),
        ringOutset: 2,
        child: GestureDetector(
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: Container(
            height: NextConfigSlider.height,
            decoration: BoxDecoration(
              color: NextConfigColors.track,
              borderRadius: BorderRadius.circular(_radius),
            ),
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: _inset + _thumbWidth + 12.r,
                    end: 18.r,
                  ),
                  child: NextConfigLabel(label: label, action: action),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(_inset),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        _travel = (constraints.maxWidth - _thumbWidth).clamp(
                          1.0,
                          double.infinity,
                        );
                        return AnimatedBuilder(
                          animation: _progress,
                          builder: (context, child) => Align(
                            alignment: AlignmentDirectional(
                              -1 + 2 * _progress.value,
                              0,
                            ),
                            child: child,
                          ),
                          child: NextConfigThumb(
                            width: _thumbWidth,
                            height: NextConfigSlider.height - 2 * _inset,
                            busy: _busy,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
