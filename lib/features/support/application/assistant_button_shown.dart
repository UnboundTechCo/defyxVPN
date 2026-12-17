import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the home screen shows the Defyx Assistant's button: never on TV
/// and, for now, not on standby (disconnected) either. The quick menu's
/// Support still opens the chat there.
final assistantButtonShownProvider = Provider<bool>(
  (ref) =>
      NavBarMetrics.hasAssistantButton &&
      ref.watch(connectionStateProvider.select((s) => s.status)) !=
          ConnectionStatus.disconnected,
);
