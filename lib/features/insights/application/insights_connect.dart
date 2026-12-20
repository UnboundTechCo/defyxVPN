import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Starts connecting from the Insights shield, as the home screen's button
/// does. Replaced in tests.
final insightsConnectProvider = Provider<Future<void> Function(WidgetRef ref)>(
  (_) =>
      (ref) => MainScreenLogic(ref).connectOrDisconnect(),
);
