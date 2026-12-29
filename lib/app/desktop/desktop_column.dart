import 'package:defyx_vpn/app/desktop/column_barriers.dart';
import 'package:defyx_vpn/app/desktop/desktop_fit.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/layout/tone_gradient.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// On desktop, draws [child], the app, in a column down the middle of the
/// window ([DesktopFit]), with the screens' background on both sides. The
/// app sees the column as its screen. Elsewhere it is [child] alone.
class DesktopColumn extends StatelessWidget {
  const DesktopColumn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!DesktopFit.applies) return child;
    final media = MediaQuery.of(context);
    final width = DesktopFit.columnWidth(
      media.size,
      pixelRatio: media.devicePixelRatio,
    );
    // The same widgets at every window size, so that resizing keeps the
    // app's state: while the column fills the window, the sides are empty.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(child: _Side()),
        SizedBox(
          width: width,
          child: MediaQuery(
            data: media.copyWith(size: Size(width, media.size.height)),
            child: child,
          ),
        ),
        const Expanded(child: _Side()),
      ],
    );
  }
}

/// Beside the column: the screens' background in the connection's tone, so
/// that the home screen, Settings and Insights fill the window, dimmed with
/// the column under a dialog or sheet.
class _Side extends ConsumerWidget {
  const _Side();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tone = ref.watch(
      connectionStateProvider.select((state) => state.status.backgroundTone),
    );
    final barriers = ref.watch(columnBarriersProvider);
    return ToneGradientBox(
      tone: tone,
      child: ListenableBuilder(
        listenable: barriers,
        builder: (context, _) => Stack(
          fit: StackFit.expand,
          children: [
            for (final route in barriers.routes)
              ColumnBarrierShade(route: route),
          ],
        ),
      ),
    );
  }
}
