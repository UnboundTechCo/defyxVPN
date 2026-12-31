#include "window_position.h"

#include <cstdint>

#include "window_store.h"

namespace {
bool g_position_initialized = false;

bool IntersectsAnyMonitor(const RECT& window_rect) {
  struct Context {
    RECT window;
    bool found = false;
  } context{window_rect, false};
  auto callback = [](HMONITOR hmonitor, HDC, LPRECT, LPARAM lparam) -> BOOL {
    auto* callback_context = reinterpret_cast<Context*>(lparam);
    MONITORINFO monitor_info{};
    monitor_info.cbSize = sizeof(monitor_info);
    if (!GetMonitorInfoW(hmonitor, &monitor_info)) {
      return TRUE;
    }
    RECT intersection{};
    if (IntersectRect(&intersection, &monitor_info.rcWork, &callback_context->window) &&
        (intersection.right - intersection.left) >= 100 &&
        (intersection.bottom - intersection.top) >= 100) {
      callback_context->found =
          callback_context->found ||
          (callback_context->window.top >= monitor_info.rcWork.top &&
           callback_context->window.top < monitor_info.rcWork.bottom);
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
  const LONG left = work_area.right - work_area.left > width
                        ? work_area.left +
                              (work_area.right - work_area.left - width) / 2
                        : work_area.left;
  const LONG top = work_area.bottom - work_area.top > height
                       ? work_area.top +
                             (work_area.bottom - work_area.top - height) / 2
                       : work_area.top;
  SetWindowPos(window, nullptr, left, top, 0, 0,
               SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
}
}  // namespace

void RestoreWindowPosition(HWND window) {
  LONG x = 0, y = 0;
  if (!ReadWindowValue(L"WindowX", &x) ||
      !ReadWindowValue(L"WindowY", &y)) {
    g_position_initialized = true;
    CenterOnPrimaryMonitor(window);
    return;
  }
  RECT current{};
  GetWindowRect(window, &current);
  const LONG width = current.right - current.left;
  const LONG height = current.bottom - current.top;
  const int64_t right = static_cast<int64_t>(x) + width;
  const int64_t bottom = static_cast<int64_t>(y) + height;
  if (right > INT32_MAX || bottom > INT32_MAX ||
      right < INT32_MIN || bottom < INT32_MIN) {
    g_position_initialized = true;
    CenterOnPrimaryMonitor(window);
    return;
  }
  RECT rect{x, y, static_cast<LONG>(right), static_cast<LONG>(bottom)};
  g_position_initialized = true;
  if (!IntersectsAnyMonitor(rect)) {
    CenterOnPrimaryMonitor(window);
    return;
  }
  SetWindowPos(window, nullptr, rect.left, rect.top, 0, 0,
               SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
}

void SaveWindowPosition(HWND window) {
  // Maximized, it keeps the place it had before, as its size does.
  if (!g_position_initialized || IsIconic(window) || IsZoomed(window)) return;
  WINDOWPLACEMENT placement{};
  placement.length = sizeof(placement);
  if (!GetWindowPlacement(window, &placement)) return;
  RECT rect{};
  if (!GetWindowRect(window, &rect)) return;
  if (rect.right <= rect.left || rect.bottom <= rect.top) return;
  WriteWindowValue(L"WindowX", rect.left);
  WriteWindowValue(L"WindowY", rect.top);
}
