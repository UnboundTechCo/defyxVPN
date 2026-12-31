#pragma once

#include <flutter/method_channel.h>
#include <flutter/event_channel.h>
#include <flutter/standard_method_codec.h>
#include <cstddef>
#include <deque>
#include <memory>
#include <string>
#include <vector>
#include <windows.h>
#include <mutex>
#include <atomic>

class DXCoreBridge;
class SystemTray;

#define WM_PING_RESULT (WM_USER + 2)
#define WM_PROGRESS_RESULT (WM_USER + 3)
#define WM_STATUS_RESULT (WM_USER + 4)
// The app has started (see "startupDone"): FlutterWindow handles it.
#define WM_STARTUP_DONE (WM_USER + 5)

class VPNChannelHandler {
 public:
  VPNChannelHandler(flutter::BinaryMessenger* messenger,
                    HWND window_handle,
                    DXCoreBridge* dxcore,
                    SystemTray* system_tray);
  ~VPNChannelHandler();

  void SetupChannels();

  std::string GetVPNStatus() const { return vpn_status_; }

  void HandlePingResult(int ping_value);
  void DrainProgress();
  void HandleStatusResult(const std::string& status);

 private:
  static constexpr size_t kMaxPendingProgress = 2000;
  static constexpr size_t kProgressBatch = 100;

  struct ProgressBatch {
    size_t dropped = 0;
    std::vector<std::string> lines;
  };

  void SetupStatusChannel();
  void SetupProgressChannel();
  void SetupMethodChannel();
  bool UpdateTrayState(const std::string& status);
  // Passes on what call tells or asks the core beside the commands, and
  // answers it; false for any other call.
  bool TellCore(const flutter::MethodCall<flutter::EncodableValue>& call,
                flutter::MethodResult<flutter::EncodableValue>& result);

  void SendStatus();

  static bool IsStateMessage(const std::string& message);
  void EnqueueProgress(const std::string& message);
  ProgressBatch TakeProgressLocked(size_t max_lines);
  void SendProgress(const ProgressBatch& batch);

  flutter::BinaryMessenger* messenger_;
  HWND window_handle_;
  DXCoreBridge* dxcore_;
  SystemTray* system_tray_;

  std::string vpn_status_;
  std::mutex status_mutex_;
  std::atomic<bool> is_active_{true};

  std::mutex progress_mutex_;
  std::deque<std::string> progress_queue_;
  size_t progress_dropped_ = 0;
  bool progress_wake_posted_ = false;

  std::unique_ptr<flutter::EventChannel<flutter::EncodableValue>> status_channel_;
  std::unique_ptr<flutter::EventChannel<flutter::EncodableValue>> progress_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> method_channel_;

  std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> status_sink_;
  std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> progress_sink_;
  std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> pending_ping_result_;
};

