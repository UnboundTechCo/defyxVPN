#include "flutter_window.h"

#include <optional>

#include "dxcore_bridge.h"
#include "system_tray.h"
#include "registry_manager.h"
#include "system_proxy.h"
#include "vpn_channel_handler.h"
#include "flutter/generated_plugin_registrant.h"
#include "window_position.h"
FlutterWindow::FlutterWindow(const flutter::DartProject& project,
                             bool tunnel_mode)
    : project_(project), tunnel_mode_(tunnel_mode) {}
FlutterWindow::~FlutterWindow() {}

// Never destroyed: the core's threads run, and may call it, until the process
// ends.
static DXCoreBridge& g_dxcore = *new DXCoreBridge();
bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }
  if (!tunnel_mode_) {
    RestoreWindowPosition(GetHandle());
  }

  RECT frame = GetClientArea();

  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  // Check if window should start minimized
  RegistryManager registry;
  bool shouldShowWindow = !tunnel_mode_ && !registry.GetStartMinimized();

  flutter_controller_->engine()->SetNextFrameCallback([&, shouldShowWindow]() {
    if (shouldShowWindow) {
      this->Show();
    }
  });

  flutter_controller_->ForceRedraw();

  auto messenger = flutter_controller_->engine()->messenger();

  g_dxcore.Load();

  // Setup VPN channel handler for all Flutter communication
  vpn_channel_handler_ = std::make_unique<VPNChannelHandler>(
      messenger, GetHandle(), &g_dxcore, nullptr);
  vpn_channel_handler_->SetupChannels();

  // Initialize system tray
  if (!tunnel_mode_) {
    system_tray_ = std::make_unique<SystemTray>();
    system_tray_->Initialize(
        GetHandle(),
        GetModuleHandle(nullptr),
        [this](SystemTray::TrayAction action) {
          HandleTrayAction(action);
        });

    // Update VPN channel handler with system tray reference
    if (vpn_channel_handler_) {
      vpn_channel_handler_ = std::make_unique<VPNChannelHandler>(
          messenger, GetHandle(), &g_dxcore, system_tray_.get());
      vpn_channel_handler_->SetupChannels();
    }

    system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Standby);
    system_tray_->UpdateTooltip(L"DefyxVPN - Ready");
    LoadTrayPreferences();
  }

  return true;
}

void FlutterWindow::OnDestroy() {
  // The core runs on, but must not report to what is destroyed below.
  g_dxcore.SetProgressCallback(nullptr);

  if (system_tray_) {
    if (system_tray_->GetSystemProxy()) {
      ClearCoreProxy();
    }
    system_tray_->Cleanup();
  }

  flutter_controller_ = nullptr;
  // Not destroyed, as the process ends next: threads of the handler may still
  // wait for the core, and then use it and the tray.
  static_cast<void>(vpn_channel_handler_.release());
  static_cast<void>(system_tray_.release());

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (system_tray_ && system_tray_->HandleMessage(message, wparam, lparam)) {
    return 0;
  }

  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_MOVE:
    case WM_SIZE:
      if (!tunnel_mode_) {
        SaveWindowPosition(hwnd);
      }
      break;
    case WM_CLOSE:
      if (system_tray_ && !system_tray_->GetForceClose()) {
        ShowWindow(hwnd, SW_HIDE);
        return 0;
      } else {
        DestroyWindow(hwnd);
        return 0;
      }
      break;

    case WM_ENDSESSION:
      // Windows needs the app closed: for an update, an uninstall, a sign-out
      // or a shutdown. An app that stays instead, as in the tray, is killed
      // after a while (30 seconds for an update) and reported as a hang.
      if (wparam != FALSE) {
        DestroyWindow(hwnd);
      }
      return 0;

    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;

    case WM_SHOWWINDOW:
      // Shown, or hidden: closing and minimizing hide the window (to the
      // tray).
      if (wparam != FALSE || startup_done_) {
        SetViewVisible(wparam != FALSE);
      }
      break;

    case WM_STARTUP_DONE:
      // Started in the tray, or hidden there during start-up: until the
      // window is opened, stop drawing.
      startup_done_ = true;
      if (!IsWindowVisible(hwnd)) {
        SetViewVisible(false);
      }
      return 0;

    case WM_PING_RESULT: {
      int ping_value = static_cast<int>(lparam);
      if (vpn_channel_handler_) {
        vpn_channel_handler_->HandlePingResult(ping_value);
      }
      return 0;
    }
    case WM_PROGRESS_RESULT: {
      if (vpn_channel_handler_) {
        vpn_channel_handler_->DrainProgress();
      }
      return 0;
    }
    case WM_STATUS_RESULT: {
      std::unique_ptr<std::string> status_ptr(reinterpret_cast<std::string*>(lparam));
      if (vpn_channel_handler_) {
        const std::string status = status_ptr ? *status_ptr : std::string();
        vpn_channel_handler_->HandleStatusResult(status);
      }
      return 0;
    }
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

// Hiding the window hides only the top-level window. The engine counts the
// Flutter view's child window as visible until it is resized to nothing (as on
// a real minimize, which this app turns into hiding) or destroyed. So the app
// stayed "inactive" rather than "hidden" in the tray, and went on drawing
// frames, the animations included, for a window no one could see. The view's
// visibility is reported here as the engine's own handling of a window does.
void FlutterWindow::SetViewVisible(bool visible) {
  if (!flutter_controller_ || !flutter_controller_->view()) {
    return;
  }
  flutter_controller_->engine()->ProcessExternalWindowMessage(
      flutter_controller_->view()->GetNativeWindow(), WM_SHOWWINDOW,
      visible ? TRUE : FALSE, 0);
}
