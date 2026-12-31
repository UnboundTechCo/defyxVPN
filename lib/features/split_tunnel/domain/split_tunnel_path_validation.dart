final RegExp _windowsDrive = RegExp(r'^[A-Za-z]:[^<>:"|?*]*$');
final RegExp _windowsAbsolute = RegExp(r'^[A-Za-z]:[\\/][^<>:"|?*]*$');
final RegExp _windowsUnc = RegExp(r'^\\\\[^\\/]+\\[^\\/]+(?:\\[^<>:"|?*]+)*$');
final RegExp _windowsSlashUnc = RegExp(r'^//[^/]+/[^/]+(?:/[^<>:"|?*]+)*$');
final RegExp _windowsRelative = RegExp(r'^[^<>:"|?*]+$');

bool isValidWindowsPath(String value) {
  if (value.isEmpty) return false;
  if (_windowsDrive.hasMatch(value)) return true;
  if (_windowsAbsolute.hasMatch(value)) return true;
  if (_windowsUnc.hasMatch(value)) return true;
  if (_windowsSlashUnc.hasMatch(value)) return true;
  return _windowsRelative.hasMatch(value);
}

bool isValidLinuxPath(String value) =>
    value.isNotEmpty && !value.contains('\u0000');
