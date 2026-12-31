import 'package:defyx_vpn/core/tv/pinned_header_scope.dart';
import 'package:defyx_vpn/shared/layout/tone_gradient.dart';
import 'package:defyx_vpn/shared/widgets/collapsing_header.dart';
import 'package:flutter/widgets.dart';

/// The scrolling content of a page under Preferences: a back chevron over the
/// [title], which collapse into one bar as [slivers] scroll up and stay at the
/// top.
class CollapsingHeaderScrollView extends StatefulWidget {
  const CollapsingHeaderScrollView({
    super.key,
    required this.title,
    required this.onBack,
    required this.tone,
    required this.slivers,
  });

  final String title;
  final VoidCallback onBack;

  /// The tone of the background the page is on.
  final BackgroundTone tone;
  final List<Widget> slivers;

  @override
  State<CollapsingHeaderScrollView> createState() =>
      _CollapsingHeaderScrollViewState();
}

class _CollapsingHeaderScrollViewState
    extends State<CollapsingHeaderScrollView> {
  final FocusNode _headerNode = FocusNode(
    debugLabel: 'CollapsingHeader',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _headerNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PinnedHeaderScope(
      headerNode: _headerNode,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: CollapsingHeaderDelegate(
              title: widget.title,
              onBack: widget.onBack,
              focusNode: _headerNode,
              metrics: CollapsingHeaderMetrics.of(context, widget.title),
              shade: toneGradient(widget.tone).colors.first,
            ),
          ),
          ...widget.slivers,
        ],
      ),
    );
  }
}
