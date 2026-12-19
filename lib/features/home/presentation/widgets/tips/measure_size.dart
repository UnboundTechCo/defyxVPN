import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports the real, unconstrained size of [child] after every layout pass.
/// Manually estimating text height (via TextPainter) proved unreliable across
/// languages/fonts (line-height metrics differ per font, mixed-script bidi
/// text can wrap differently than a plain LTR measurement predicts); actually
/// measuring the on-screen content is the only way to size the card exactly
/// right regardless of language.
class MeasureSize extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onChange;

  const MeasureSize({
    super.key,
    required this.onChange,
    required Widget super.child,
  });

  @override
  MeasureSizeRenderObject createRenderObject(BuildContext context) =>
      MeasureSizeRenderObject(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    MeasureSizeRenderObject renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

class MeasureSizeRenderObject extends RenderProxyBox {
  ValueChanged<Size> onChange;
  Size? _oldSize;

  MeasureSizeRenderObject(this.onChange);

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
