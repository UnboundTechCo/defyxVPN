import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/measure_size.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_content.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_link.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// The tip box's pages, swiped by touch or mouse. Each page reports its
/// text's height, so the card can size itself to the tip shown.
class TipsPager extends StatelessWidget {
  const TipsPager({
    super.key,
    required this.controller,
    required this.tips,
    required this.onPageChanged,
    required this.onMeasured,
    required this.onOpenLink,
  });

  final PageController controller;
  final List<Hint> tips;
  final ValueChanged<int> onPageChanged;
  final void Function(int index, Size size) onMeasured;
  final void Function(Hint hint, String link) onOpenLink;

  /// The link [hint] opens when tapped, or null. None on TV: the card is
  /// not a D-pad focus stop, so a remote could never open it.
  static String? linkOf(Hint hint) =>
      TvSupport.isTv ? null : safeTipLink(hint.url);

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      child: PageView.builder(
        controller: controller,
        itemCount: tips.length,
        onPageChanged: onPageChanged,
        itemBuilder: (context, index) {
          final hint = tips[index];
          final link = linkOf(hint);
          final content = OverflowBox(
            alignment: AlignmentDirectional.topStart,
            minHeight: 0,
            maxHeight: double.infinity,
            child: MeasureSize(
              onChange: (size) => onMeasured(index, size),
              child: TipContent(
                title: hint.title,
                message: hint.message,
                showLinkCue: link != null,
              ),
            ),
          );
          if (link == null) return content;
          return TipLinkTarget(
            onTap: () => onOpenLink(hint, link),
            child: content,
          );
        },
      ),
    );
  }
}
