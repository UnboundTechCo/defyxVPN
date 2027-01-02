/// What the backend says to a device that uses a config from an imported file.
sealed class ImportedDeviceAnswer {
  const ImportedDeviceAnswer();
}

/// The device counts among those of the config's owner, as entry [id].
class DeviceCounted extends ImportedDeviceAnswer {
  const DeviceCounted(this.id, {this.methods = const []});

  final int? id;

  /// What the plan has now, as in a new file. None from an older backend, or
  /// while it can't read them all.
  final List<Map<String, dynamic>> methods;
}

/// The plan is on as many devices as it allows.
class DeviceLimitReached extends ImportedDeviceAnswer {
  const DeviceLimitReached();
}

/// The owner removed this device from their list.
class DeviceRemoved extends ImportedDeviceAnswer {
  const DeviceRemoved();
}
