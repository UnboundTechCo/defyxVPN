import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NextConfigSlider extends StatefulWidget {
  const NextConfigSlider({super.key, required this.onNext});

  final Future<bool> Function() onNext;

  static double get height => 32.r;

  @override
  State<NextConfigSlider> createState() => _NextConfigSliderState();
}

class _NextConfigSliderState extends State<NextConfigSlider>
    with SingleTickerProviderStateMixin {
  static const _trackColor = Color(0xFF203332);
  static const _thumbColor = Color(0xFFC3FDBF);
  static const _actionColor = Color(0xFFB2FFB9);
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
              color: _trackColor,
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
                  child: _label(label, action),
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
                          child: _thumb(),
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

  Widget _label(String label, String action) {
    final at = label.indexOf(action);
    const actionStyle = TextStyle(color: _actionColor);
    return Text.rich(
      TextSpan(
        children: at < 0
            ? [TextSpan(text: label)]
            : [
                TextSpan(text: label.substring(0, at)),
                TextSpan(text: action, style: actionStyle),
                TextSpan(text: label.substring(at + action.length)),
              ],
      ),
      maxLines: 1,
      softWrap: false,
      style: TextStyle(
        color: Colors.white,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.3,
        height: 1,
      ),
    );
  }

  Widget _thumb() {
    final thumbHeight = NextConfigSlider.height - 2 * _inset;
    return Container(
      width: _thumbWidth,
      height: thumbHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _thumbColor,
        borderRadius: BorderRadius.circular(thumbHeight / 2),
      ),
      child: _busy
          ? SizedBox.square(
              dimension: 12.r,
              child: const CircularProgressIndicator(
                strokeWidth: 1.6,
                color: _trackColor,
              ),
            )
          : _chevrons(),
    );
  }

  Widget _chevrons() {
    final size = 16.r;
    return SizedBox(
      width: size + 7.r,
      height: size,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            child: Icon(
              Icons.chevron_right_rounded,
              size: size,
              color: _trackColor.withValues(alpha: 0.3),
            ),
          ),
          PositionedDirectional(
            start: 7.r,
            child: Icon(
              Icons.chevron_right_rounded,
              size: size,
              color: _trackColor,
            ),
          ),
        ],
      ),
    );
  }
}
