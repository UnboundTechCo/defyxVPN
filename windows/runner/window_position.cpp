#include "window_position.h"

#include <algorithm>

namespace {
constexpr wchar_t kPreferencesPath[] = L"Software\\DefyxVPN";

bool ReadDword(const wchar_t* name, DWORD* value) {
  HKEY key = nullptr;
  if (RegOpenKeyExW(HKEY_CURRENT_USER, kPreferencesPath, 0, KEY_QUERY_VALUE,
                    &key) != ERROR_SUCCESS) {
    return false;
  }
  DWORD size = sizeof(DWORD);
  const bool ok = RegQueryValueExW(key, name, nullptr, nullptr,
                                   reinterpret_cast<LPBYTE>(value),
                                   &size) == ERROR_SUCCESS;
  RegCloseKey(key);
  return ok;
}

void WriteDword(const wchar_t* name, DWORD value) {
  HKEY key = nullptr;
  if (RegCreateKeyExW(HKEY_CURRENT_USER, kPreferencesPath, 0, nullptr, 0,
                      KEY_SET_VALUE, nullptr, &key, nullptr) != ERROR_SUCCESS) {
    return;
  }
  RegSetValueExW(key, name, 0, REG_DWORD,
                 reinterpret_cast<const BYTE*>(&value), sizeof(value));
  RegCloseKey(key);
}

bool IntersectsAnyMonitor(const RECT& window_rect) {
  struct Context {
    RECT window;
    bool found = false;
  } context{window_rect, false};
  auto callback = [](HMONITOR, HDC, LPRECT monitor, LPARAM lparam) -> BOOL {
    auto* context = reinterpret_cast<Context*>(lparam);
    RECT intersection{};
    if (IntersectRect(&intersection, monitor, &context->window) &&
        (intersection.right - intersection.left) >= 100 &&
        (intersection.bottom - intersection.top) >= 100) {
      context->found = true;
    }
    return TRUE;
  };
  EnumDisplayMonitors(nullptr, nullptr, callback,
                      reinterpret_cast<LPARAM>(&context));
  return context.found;
}

void CenterOnPrimaryMonitor(HWND window) {
  RECT work_area{};
  SystemParametersInfoW(SPI_GETWORKAREA, 0, &work_area, 0);
  RECT window_rect{};
  GetWindowRect(window, &window_rect);
  const LONG width = window_rect.right - window_rect.left;
  const LONG height = window_rect.bottom - window_rect.top;
  const LONG left =
      work_area.left + (work_area.right - work_area.left - width) / 2;
  const LONG top =
      work_area.top + (work_area.bottom - work_area.top - height) / 2;
  SetWindowPos(window, nullptr, left, top, 0, 0,
               SWP_NOSIZE | SWP_NOZORDER);
}
}  // namespace

void RestoreWindowPosition(HWND window) {
  DWORD x = 0, y = 0, width = 0, height = 0;
  if (!ReadDword(L"WindowX", &x) || !ReadDword(L"WindowY", &y) ||
      !ReadDword(L"WindowWidth", &width) ||
      !ReadDword(L"WindowHeight", &height) || width == 0 || height == 0) {
    CenterOnPrimaryMonitor(window);
    return;
  }
  RECT rect{static_cast<LONG>(x), static_cast<LONG>(y),
            static_cast<LONG>(x + width), static_cast<LONG>(y + height)};
  if (!IntersectsAnyMonitor(rect)) {
    CenterOnPrimaryMonitor(window);
    return;
  }
  SetWindowPos(window, nullptr, rect.left, rect.top, rect.right - rect.left,
               rect.bottom - rect.top, SWP_NOZORDER);
}

void SaveWindowPosition(HWND window) {
  if (IsIconic(window)) return;
  WINDOWPLACEMENT placement{};
  placement.length = sizeof(placement);
  if (!GetWindowPlacement(window, &placement)) return;
  RECT rect = placement.rcNormalPosition;
  if (rect.right <= rect.left || rect.bottom <= rect.top) return;
  WriteDword(L"WindowX", static_cast<DWORD>(rect.left));
  WriteDword(L"WindowY", static_cast<DWORD>(rect.top));
  WriteDword(L"WindowWidth",
             static_cast<DWORD>(rect.right - rect.left));
  WriteDword(L"WindowHeight",
             static_cast<DWORD>(rect.bottom - rect.top));
}
