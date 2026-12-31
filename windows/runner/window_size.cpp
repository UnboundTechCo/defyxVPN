#include "window_size.h"

#include <algorithm>

#include "window_store.h"

namespace {
constexpr wchar_t kWidth[] = L"WindowWidth";
constexpr wchar_t kHeight[] = L"WindowHeight";
constexpr wchar_t kMaximized[] = L"WindowMaximized";

// Larger than any screen: a stored size past it was not saved by the app.
constexpr LONG kMaxLogicalSize = 16384;

// Set once the kept size has been restored: until then a resize is the
// window being made, not the user's.
bool g_size_restored = false;

// Logical (96 DPI) pixels to |window|'s physical pixels, and back. Sizes are
// kept logical, so a window keeps its size when the display scale changes.
int ToPhysical(HWND window, int logical) {
  return MulDiv(logical, static_cast<int>(GetDpiForWindow(window)), 96);
}

int ToLogical(HWND window, int physical) {
  return MulDiv(physical, 96, static_cast<int>(GetDpiForWindow(window)));
}
}  // namespace

void LimitWindowSize(HWND window, MINMAXINFO* info) {
  info->ptMinTrackSize.x = ToPhysical(window, kWindowWidth);
  info->ptMinTrackSize.y = ToPhysical(window, kWindowHeight);
}

void RestoreWindowSize(HWND window) {
  g_size_restored = true;
  LONG width = 0, height = 0;
  if (!ReadWindowValue(kWidth, &width) || !ReadWindowValue(kHeight, &height) ||
      width <= 0 || height <= 0 || width > kMaxLogicalSize ||
      height > kMaxLogicalSize) {
    return;
  }
  MONITORINFO monitor{};
  monitor.cbSize = sizeof(monitor);
  RECT current{};
  if (!GetMonitorInfoW(MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST),
                       &monitor) ||
      !GetWindowRect(window, &current)) {
    return;
  }
  // Within the screen from where the window opens: the screen may be
  // smaller than the one it was saved on. The least size (LimitWindowSize)
  // still wins over a very small screen.
  const RECT& work = monitor.rcWork;
  const int room_width =
      std::max(0, static_cast<int>(work.right - current.left));
  const int room_height =
      std::max(0, static_cast<int>(work.bottom - current.top));
  SetWindowPos(
      window, nullptr, 0, 0,
      std::min(ToPhysical(window, static_cast<int>(width)), room_width),
      std::min(ToPhysical(window, static_cast<int>(height)), room_height),
      SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE);
}

// Not while hidden (in the tray), where the user does not size it: a window
// that starts there would otherwise lose its maximized state before it is
// first shown.
void SaveWindowSize(HWND window) {
  if (!g_size_restored || !IsWindowVisible(window) || IsIconic(window)) {
    return;
  }
  if (IsZoomed(window)) {
    WriteWindowValue(kMaximized, 1);
    return;
  }
  RECT rect{};
  if (!GetWindowRect(window, &rect) || rect.right <= rect.left ||
      rect.bottom <= rect.top) {
    return;
  }
  WriteWindowValue(
      kWidth, ToLogical(window, static_cast<int>(rect.right - rect.left)));
  WriteWindowValue(
      kHeight, ToLogical(window, static_cast<int>(rect.bottom - rect.top)));
  WriteWindowValue(kMaximized, 0);
}

// SW_RESTORE, used here before, would also take a hidden maximized window out
// of maximized. The kept state decides instead: a window that starts in the
// tray has not been maximized yet when it is first shown.
void ShowWindowAsSaved(HWND window) {
  LONG maximized = 0;
  if (IsIconic(window)) {
    ShowWindow(window, SW_RESTORE);
  } else if (IsZoomed(window) ||
             (ReadWindowValue(kMaximized, &maximized) && maximized != 0)) {
    ShowWindow(window, SW_SHOWMAXIMIZED);
  } else {
    ShowWindow(window, SW_SHOWNORMAL);
  }
}
