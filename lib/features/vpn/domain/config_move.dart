/// One of the user's moves while connected, through the core's connection
/// methods: to the config after or before the one in use within its step,
/// or to the step after or before it. The app calls a step a group. A step
/// with a single config moves to the step after or before instead.
enum ConfigMove {
  nextConfig('nextConfig'),
  previousConfig('previousConfig'),
  nextGroup('nextStep'),
  previousGroup('previousStep');

  const ConfigMove(this.method);

  /// The `com.defyx.vpn` channel method that asks the core for it.
  final String method;
}
