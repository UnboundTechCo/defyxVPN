/// The subscription that methods from an imported file belong to.
class ImportedPlan {
  const ImportedPlan({required this.id, required this.link, this.deviceId});

  final String id;

  /// The address of one of its methods, which only who has the file knows.
  final String link;

  /// This device's entry among the owner's devices, once it has one.
  final int? deviceId;
}
