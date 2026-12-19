import 'package:flutter_riverpod/flutter_riverpod.dart';

/// When a connection last failed while the app ran (the core gave up on
/// every method). Read by the tip box, which then shows the tips tagged
/// `after_failure` first. Not stored, not sent anywhere.
final lastConnectFailureProvider = StateProvider<DateTime?>((ref) => null);
