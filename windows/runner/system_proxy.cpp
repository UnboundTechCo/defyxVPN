#include "system_proxy.h"

#include <windows.h>

#include <string>

namespace {

constexpr wchar_t kInternetSettings[] =
    L"Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings";

// Where the core listens, as its WinSetSystemProxy writes it.
constexpr wchar_t kCoreAddress[] = L"127.0.0.1:5000";

bool PointsAtCore() {
  // A longer address doesn't fit, which reads as a failure: not the core's.
  wchar_t address[32] = {};
  DWORD size = sizeof(address);
  return RegGetValueW(HKEY_CURRENT_USER, kInternetSettings, L"ProxyServer",
                      RRF_RT_REG_SZ, nullptr, address, &size) == ERROR_SUCCESS &&
         std::wstring(address) == kCoreAddress;
}

}  // namespace

void ClearCoreProxy() {
  if (!PointsAtCore()) {
    return;
  }

  // What the core leaves behind when it disconnects.
  const DWORD off = 0;
  RegSetKeyValueW(HKEY_CURRENT_USER, kInternetSettings, L"ProxyEnable",
                  REG_DWORD, &off, sizeof(off));
  for (const wchar_t* name : {L"ProxyServer", L"ProxyOverride"}) {
    RegSetKeyValueW(HKEY_CURRENT_USER, kInternetSettings, name, REG_SZ, L"",
                    sizeof(L""));
  }
}
