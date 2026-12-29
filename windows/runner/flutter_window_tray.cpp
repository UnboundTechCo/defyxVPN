// The tray's side of FlutterWindow: its preferences and what its menu does.
#include "flutter_window.h"

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <string>
#include <utility>

#include "registry_manager.h"
#include "system_proxy.h"
#include "system_tray.h"
#include "utils.h"
#include "window_size.h"

namespace {

std::unique_ptr<flutter::EncodableValue> Arguments(const char* key,
                                                   flutter::EncodableValue value) {
  flutter::EncodableMap arguments;
  arguments[flutter::EncodableValue(key)] = std::move(value);
  return std::make_unique<flutter::EncodableValue>(std::move(arguments));
}

}  // namespace

void FlutterWindow::InvokeDart(const std::string& method,
                               std::unique_ptr<flutter::EncodableValue> arguments) {
  if (!flutter_controller_) {
    return;
  }
  flutter::MethodChannel<flutter::EncodableValue> channel(
      flutter_controller_->engine()->messenger(), "com.defyx.vpn",
      &flutter::StandardMethodCodec::GetInstance());
  channel.InvokeMethod(method, std::move(arguments));
}

void FlutterWindow::LoadTrayPreferences() {
  RegistryManager registry;
  system_tray_->SetLaunchOnStartup(registry.IsLaunchOnStartupEnabled());
  system_tray_->SetStartMinimized(registry.GetStartMinimized());
  system_tray_->SetForceClose(registry.GetForceClose());

  const bool sound_effect = registry.GetSoundEffect();
  system_tray_->SetSoundEffect(sound_effect);

  const int service_mode = registry.GetServiceMode();
  if (service_mode >= 0 && service_mode <= 2) {
    system_tray_->SetProxyService(service_mode == 0);
    system_tray_->SetSystemProxy(service_mode == 1);
    system_tray_->SetVPNMode(service_mode == 2);
  }
  if (system_tray_->GetSystemProxy()) {
    ClearCoreProxy();
  }

  InvokeDart("setSoundEffect",
             Arguments("value", flutter::EncodableValue(sound_effect)));
}

void FlutterWindow::OpenWindow() {
  ShowWindowAsSaved(GetHandle());
  SetForegroundWindow(GetHandle());
}

void FlutterWindow::HandleTrayAction(SystemTray::TrayAction action) {
  HWND hwnd = GetHandle();
  RegistryManager registry;

  switch (action) {
    case SystemTray::TrayAction::ShowWindow:
      OpenWindow();
      break;

    case SystemTray::TrayAction::ToggleWindow:
      if (IsWindowVisible(hwnd)) {
        ShowWindow(hwnd, SW_HIDE);
      } else {
        OpenWindow();
      }
      break;

    case SystemTray::TrayAction::LaunchOnStartup: {
      const bool enabled = !registry.IsLaunchOnStartupEnabled();
      registry.SetLaunchOnStartup(enabled);
      system_tray_->SetLaunchOnStartup(enabled);
      break;
    }

    case SystemTray::TrayAction::StartMinimized: {
      const bool value = system_tray_->GetStartMinimized();
      registry.SetStartMinimized(value);
      InvokeDart("setStartMinimized",
                 Arguments("value", flutter::EncodableValue(value)));
      break;
    }

    case SystemTray::TrayAction::ForceClose: {
      const bool value = system_tray_->GetForceClose();
      registry.SetForceClose(value);
      InvokeDart("setForceClose",
                 Arguments("value", flutter::EncodableValue(value)));
      break;
    }

    case SystemTray::TrayAction::SoundEffect: {
      const bool value = system_tray_->GetSoundEffect();
      registry.SetSoundEffect(value);
      InvokeDart("setSoundEffect",
                 Arguments("value", flutter::EncodableValue(value)));
      break;
    }

    case SystemTray::TrayAction::ProxyService:
      registry.SetServiceMode(0);
      break;

    case SystemTray::TrayAction::SystemProxy:
      registry.SetServiceMode(1);
      break;

    case SystemTray::TrayAction::VPNMode:
      registry.SetServiceMode(2);
      break;

    case SystemTray::TrayAction::OpenIntroduction:
      OpenWindow();
      InvokeDart("openIntroduction");
      break;

    case SystemTray::TrayAction::OpenSpeedTest:
      OpenWindow();
      InvokeDart("openSpeedTest");
      break;

    case SystemTray::TrayAction::OpenLogs:
      OpenWindow();
      InvokeDart("openLogs");
      break;

    case SystemTray::TrayAction::OpenPreferences:
      OpenWindow();
      InvokeDart("openPreferences");
      break;

    case SystemTray::TrayAction::ConnectionStatusClick: {
      OpenWindow();
      const std::wstring status = system_tray_->GetConnectionStatusText();
      InvokeDart("handleConnectionStatusClick",
                 Arguments("status", flutter::EncodableValue(
                                         Utf8FromUtf16(status.c_str()))));
      break;
    }

    case SystemTray::TrayAction::Exit:
      DestroyWindow(hwnd);
      break;
  }
}
