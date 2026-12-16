class FlowlineSettings {
  List<String> disabledAdmob;
  List<String> baseUrls;

  /// R4: try first the method that worked on this network before
  /// (NetworkMemory). Off unless the flowline settings say `true`.
  bool networkMemory;

  FlowlineSettings({
    required this.disabledAdmob,
    required this.baseUrls,
    this.networkMemory = false,
  });

  /// Missing fields (older flowline blobs carry none) read as empty lists.
  factory FlowlineSettings.fromJson(Map<String, dynamic> json) {
    final disabledAdmob = List<String>.from(
      json["disabledAdmob"] as List? ?? const [],
    ).map((v) => v.toLowerCase()).toList();

    final baseUrls = List<String>.from(
      json["backendUrls"] as List? ?? const [],
    );
    return FlowlineSettings(
      disabledAdmob: disabledAdmob,
      baseUrls: baseUrls,
      networkMemory: json["networkMemory"] == true,
    );
  }
}
