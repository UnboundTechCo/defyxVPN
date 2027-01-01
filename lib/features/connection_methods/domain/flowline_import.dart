/// How the import of a config file ended.
enum FlowlineImport {
  /// The file's configs are in the list now.
  configs,

  /// The file opened, but holds no config that still works, only the built-in
  /// methods.
  noConfigs,

  /// The core couldn't open the file: not one of ours, or damaged.
  unreadable,
}
