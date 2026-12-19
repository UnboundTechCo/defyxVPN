import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The next-config slider's colours.
abstract final class NextConfigColors {
  static const track = Color(0xFF203332);
  static const thumb = Color(0xFFC3FDBF);
  static const action = Color(0xFFB2FFB9);
}

/// The slider's text, its [action] word picked out in green.
class NextConfigLabel extends StatelessWidget {
  const NextConfigLabel({super.key, required this.label, required this.action});

  final String label;
  final String action;

  @override
  Widget build(BuildContext context) {
    final at = label.indexOf(action);
    const actionStyle = TextStyle(color: NextConfigColors.action);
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
}

/// The part that slides: two chevrons, or a spinner while [busy].
class NextConfigThumb extends StatelessWidget {
  const NextConfigThumb({
    super.key,
    required this.width,
    required this.height,
    required this.busy,
  });

  final double width;
  final double height;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: NextConfigColors.thumb,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: busy
          ? SizedBox.square(
              dimension: 12.r,
              child: const CircularProgressIndicator(
                strokeWidth: 1.6,
                color: NextConfigColors.track,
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
              color: NextConfigColors.track.withValues(alpha: 0.3),
            ),
          ),
          PositionedDirectional(
            start: 7.r,
            child: Icon(
              Icons.chevron_right_rounded,
              size: size,
              color: NextConfigColors.track,
            ),
          ),
        ],
      ),
    );
  }
}
