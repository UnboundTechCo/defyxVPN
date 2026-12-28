#include "window_store.h"

#include <cstring>

namespace {
constexpr wchar_t kPreferencesPath[] = L"Software\\DefyxVPN";
}  // namespace

bool ReadWindowValue(const wchar_t* name, LONG* value) {
  HKEY key = nullptr;
  if (RegOpenKeyExW(HKEY_CURRENT_USER, kPreferencesPath, 0, KEY_QUERY_VALUE,
                    &key) != ERROR_SUCCESS) {
    return false;
  }
  DWORD encoded = 0;
  DWORD size = sizeof(encoded);
  DWORD type = 0;
  const bool ok =
      RegQueryValueExW(key, name, nullptr, &type,
                       reinterpret_cast<LPBYTE>(&encoded), &size) ==
          ERROR_SUCCESS &&
      type == REG_DWORD && size == sizeof(DWORD);
  RegCloseKey(key);
  if (ok) {
    std::memcpy(value, &encoded, sizeof(*value));
  }
  return ok;
}

void WriteWindowValue(const wchar_t* name, LONG value) {
  HKEY key = nullptr;
  if (RegCreateKeyExW(HKEY_CURRENT_USER, kPreferencesPath, 0, nullptr, 0,
                      KEY_SET_VALUE, nullptr, &key, nullptr) != ERROR_SUCCESS) {
    return;
  }
  DWORD encoded = 0;
  std::memcpy(&encoded, &value, sizeof(encoded));
  RegSetValueExW(key, name, 0, REG_DWORD,
                 reinterpret_cast<const BYTE*>(&encoded), sizeof(encoded));
  RegCloseKey(key);
}
