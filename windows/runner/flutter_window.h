#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>

#include <memory>
#include <string>

#include "win32_window.h"
#include "system_tray.h"

class VPNChannelHandler;

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project,
                         bool tunnel_mode = false);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // Calls |method| of the app in Dart.
  void InvokeDart(const std::string& method,
                  std::unique_ptr<flutter::EncodableValue> arguments = nullptr);

  void LoadTrayPreferences();
  void HandleTrayAction(SystemTray::TrayAction action);

  // Shows the window, also from the tray, in front of the others.
  void OpenWindow();

  // Tells the engine whether the Flutter view can be seen. While it cannot,
  // the app is "hidden" and draws no frames.
  void SetViewVisible(bool visible);

  flutter::DartProject project_;
  bool tunnel_mode_ = false;
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;
  std::unique_ptr<SystemTray> system_tray_;
  std::unique_ptr<VPNChannelHandler> vpn_channel_handler_;

  // Set once the app has started (WM_STARTUP_DONE). Start-up needs frames
  // (the splash, the main screen), so a hidden window is only
  // reported hidden from then on.
  bool startup_done_ = false;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
