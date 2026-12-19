#include "vpn_channel_handler.h"

#include <cstdint>
#include <thread>
#include <utility>
#include "dxcore_bridge.h"
#include "system_tray.h"

namespace {

// Recursively deletes a directory's contents (but not the directory itself).
void DeleteDirectoryContentsRecursive(const std::wstring& dir) {
  std::wstring pattern = dir + L"\\*";
  WIN32_FIND_DATAW find_data;
  HANDLE find_handle = FindFirstFileW(pattern.c_str(), &find_data);
  if (find_handle == INVALID_HANDLE_VALUE) return;

  do {
    const std::wstring name = find_data.cFileName;
    if (name == L"." || name == L"..") continue;

    const std::wstring full_path = dir + L"\\" + name;
    if (find_data.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) {
      DeleteDirectoryContentsRecursive(full_path);
      RemoveDirectoryW(full_path.c_str());
    } else {
      SetFileAttributesW(full_path.c_str(), FILE_ATTRIBUTE_NORMAL);
      DeleteFileW(full_path.c_str());
    }
  } while (FindNextFileW(find_handle, &find_data));

  FindClose(find_handle);
}

std::wstring Utf8ToWide(std::string_view utf8) {
  if (utf8.empty()) {
    return {};
  }

  const int input_size = static_cast<int>(utf8.size());
  const int required = MultiByteToWideChar(
      CP_UTF8, MB_ERR_INVALID_CHARS,
      utf8.data(), input_size,
      nullptr, 0);

  if (required == 0) {
    return {};
  }

  std::wstring wide(required, L'\0');
  const int converted = MultiByteToWideChar(
      CP_UTF8, MB_ERR_INVALID_CHARS,
      utf8.data(), input_size,
      wide.data(), required);

  if (converted == 0) {
    return {};
  }

  return wide;
}

}  // namespace

VPNChannelHandler::VPNChannelHandler(flutter::BinaryMessenger* messenger,
                                     HWND window_handle,
                                     DXCoreBridge* dxcore,
                                     SystemTray* system_tray)
    : messenger_(messenger),
      window_handle_(window_handle),
      dxcore_(dxcore),
      system_tray_(system_tray),
      vpn_status_("disconnected") {}

VPNChannelHandler::~VPNChannelHandler() {
  is_active_ = false;
  Sleep(100);
  status_sink_.reset();
  progress_sink_.reset();
  pending_ping_result_.reset();
}

void VPNChannelHandler::SetupChannels() {
  SetupStatusChannel();
  SetupProgressChannel();
  SetupMethodChannel();
}

void VPNChannelHandler::SetupStatusChannel() {
  class StatusHandler : public flutter::StreamHandler<flutter::EncodableValue> {
   public:
    StatusHandler(VPNChannelHandler* parent) : parent_(parent) {}

   protected:
    std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>>
    OnListenInternal(const flutter::EncodableValue* arguments,
                     std::unique_ptr<flutter::EventSink<flutter::EncodableValue>>&& events) override {
      parent_->status_sink_ = std::move(events);
      return nullptr;
    }

    std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>>
    OnCancelInternal(const flutter::EncodableValue* arguments) override {
      parent_->status_sink_.reset();
      return nullptr;
    }

   private:
    VPNChannelHandler* parent_;
  };

  status_channel_ = std::make_unique<flutter::EventChannel<flutter::EncodableValue>>(
      messenger_, "com.defyx.vpn_events",
      &flutter::StandardMethodCodec::GetInstance());
  status_channel_->SetStreamHandler(std::make_unique<StatusHandler>(this));
}

void VPNChannelHandler::SetupProgressChannel() {
  class ProgressHandler : public flutter::StreamHandler<flutter::EncodableValue> {
   public:
    ProgressHandler(VPNChannelHandler* parent) : parent_(parent) {}

   protected:
    std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>>
    OnListenInternal(const flutter::EncodableValue* arguments,
                     std::unique_ptr<flutter::EventSink<flutter::EncodableValue>>&& events) override {
      parent_->progress_sink_ = std::move(events);

      parent_->dxcore_->SetProgressCallback([this, parent = parent_](const std::string& msg) {
        if (!parent->is_active_) {
          return;
        }

        parent->EnqueueProgress(msg);

        if (msg.find("Data: VPN connected") != std::string::npos) {
          {
            std::lock_guard<std::mutex> lock(parent->status_mutex_);
            parent->vpn_status_ = "connected";
          }

          PostMessage(parent->window_handle_, WM_STATUS_RESULT, 0,
                      reinterpret_cast<LPARAM>(new std::string(parent->vpn_status_)));

          if (parent->system_tray_) {
            parent->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connected);
            parent->system_tray_->UpdateTooltip(L"DefyxVPN - Connected");
            parent->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Disconnect);
          }

          std::thread([parent]() {
            if (!parent->is_active_) return;
            if (parent->system_tray_ && parent->system_tray_->GetSystemProxy()) {
              parent->dxcore_->SetSystemProxy();
            }
          }).detach();
        } else if (msg.find("Data: VPN failed") != std::string::npos) {
          {
            std::lock_guard<std::mutex> lock(parent->status_mutex_);
            parent->vpn_status_ = "disconnected";
          }

          if (parent->system_tray_) {
            parent->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Failed);
            parent->system_tray_->UpdateTooltip(L"DefyxVPN - Error");
            parent->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Error);
          }

          std::thread([parent]() {
            if (!parent->is_active_) return;
            if (parent->system_tray_ && parent->system_tray_->GetSystemProxy()) {
              parent->dxcore_->ResetSystemProxy();
            }
          }).detach();

          PostMessage(parent->window_handle_, WM_STATUS_RESULT, 0,
                      reinterpret_cast<LPARAM>(new std::string(parent->vpn_status_)));
        } else if (msg.find("Data: VPN stopped") != std::string::npos ||
                   msg.find("Data: VPN cancelled") != std::string::npos) {
          {
            std::lock_guard<std::mutex> lock(parent->status_mutex_);
            parent->vpn_status_ = "disconnected";
          }

          if (parent->system_tray_) {
            parent->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Standby);
            parent->system_tray_->UpdateTooltip(L"DefyxVPN - Disconnected");
            parent->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connect);
          }

          std::thread([parent]() {
            if (!parent->is_active_) return;
            if (parent->system_tray_ && parent->system_tray_->GetSystemProxy()) {
              parent->dxcore_->ResetSystemProxy();
            }
          }).detach();

          PostMessage(parent->window_handle_, WM_STATUS_RESULT, 0,
                      reinterpret_cast<LPARAM>(new std::string(parent->vpn_status_)));
        }
      });

      return nullptr;
    }

    std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>>
    OnCancelInternal(const flutter::EncodableValue* arguments) override {
      parent_->progress_sink_.reset();
      return nullptr;
    }

   private:
    VPNChannelHandler* parent_;
  };

  progress_channel_ = std::make_unique<flutter::EventChannel<flutter::EncodableValue>>(
      messenger_, "com.defyx.progress_events",
      &flutter::StandardMethodCodec::GetInstance());
  progress_channel_->SetStreamHandler(std::make_unique<ProgressHandler>(this));
}

void VPNChannelHandler::SetupMethodChannel() {
  method_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger_, "com.defyx.vpn",
      &flutter::StandardMethodCodec::GetInstance());

  method_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        const auto& method = call.method_name();

        auto get_string_arg = [&](const flutter::EncodableMap& map,
                                  const char* key) -> std::string {
          auto it = map.find(flutter::EncodableValue(key));
          if (it != map.end() && std::holds_alternative<std::string>(it->second)) {
            return std::get<std::string>(it->second);
          }
          return {};
        };

        if (method == "connect") {
          vpn_status_ = "connected";
          SendStatus();
          result->Success(flutter::EncodableValue(true));
          return;
        }

        if (method == "disconnect") {
          {
            std::lock_guard<std::mutex> lock(status_mutex_);
            vpn_status_ = "disconnecting";
          }

          if (system_tray_) {
            system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Disconnecting);
            system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
            system_tray_->UpdateTooltip(L"DefyxVPN - Disconnecting ...");
          }

          SendStatus();

          dxcore_->StopVPN();
          dxcore_->Stop();
          Sleep(50);

          {
            std::lock_guard<std::mutex> lock(status_mutex_);
            vpn_status_ = "disconnected";
          }

          if (system_tray_) {
            system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Standby);
            system_tray_->UpdateTooltip(L"DefyxVPN - Disconnected");
            system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connect);
          }

          std::thread([this]() {
            if (!is_active_) return;
            if (system_tray_ && system_tray_->GetSystemProxy()) {
              dxcore_->ResetSystemProxy();
            }
          }).detach();

          SendStatus();
          result->Success(flutter::EncodableValue(true));
          return;
        }

        if (method == "prepareVPN" || method == "grantVpnPermission") {
          result->Success(flutter::EncodableValue(true));
          return;
        }

        if (method == "startTun2socks" || method == "stopTun2Socks") {
          result->Success(flutter::EncodableValue(true));
          return;
        }

        if (method == "isVpnModeEnabled") {
          result->Success(flutter::EncodableValue(
              system_tray_ ? system_tray_->GetVPNMode() : false));
          return;
        }

        if (method == "RunAsAdmin") {
          if (!call.arguments() ||
              !std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            result->Error("invalid_arguments", "Expected path and arguments.");
            return;
          }
          const auto& m = std::get<flutter::EncodableMap>(*call.arguments());
          const std::wstring path = Utf8ToWide(get_string_arg(m, "path"));
          const std::wstring arguments =
              Utf8ToWide(get_string_arg(m, "arguments"));
          if (path.empty()) {
            result->Error("invalid_arguments", "Executable path is empty.");
            return;
          }
          HINSTANCE exe_result = ShellExecuteW(
            nullptr,
            L"runas",
            path.c_str(),
            arguments.c_str(),
            nullptr,
            SW_SHOWNORMAL
          );
          result->Success(flutter::EncodableValue(
              static_cast<std::int64_t>(
                  reinterpret_cast<std::intptr_t>(exe_result))));
          return;
        }

        if (method == "startTunnel") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            dxcore_->SetSplitTunnel(get_string_arg(m, "mode"), get_string_arg(m, "rules"),
                                    get_string_arg(m, "apps"));
            dxcore_->SetTunnelDNS(get_string_arg(m, "dns"));
          }
          result->Success(flutter::EncodableValue(dxcore_->StartTunnel() != 0));
          return;
        }

        if (method == "getTunnelDns") {
          result->Success(flutter::EncodableValue(dxcore_->GetTunnelDNS()));
          return;
        }

        if (method == "stopTunnel") {
          dxcore_->StopTunnel();
          result->Success(flutter::EncodableValue(true));
          return;
        }

        if (method == "getVpnStatus") {
          result->Success(flutter::EncodableValue(vpn_status_));
          return;
        }

        if (method == "isTunnelRunning") {
          result->Success(flutter::EncodableValue(vpn_status_ == "connected"));
          return;
        }

        if (method == "calculatePing") {
          pending_ping_result_ = std::move(result);

          std::thread([this]() {
            try {
              SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_BELOW_NORMAL);

              int ping = dxcore_->MeasurePing();

              if (ping <= 0) ping = 0;
              if (ping > 9999) ping = 9999;

              PostMessage(window_handle_, WM_PING_RESULT, 0,
                         static_cast<LPARAM>(ping));

            } catch (...) {
              PostMessage(window_handle_, WM_PING_RESULT, 0,
                         static_cast<LPARAM>(0));
            }
          }).detach();

          return;
        }

        // The exit country ("xx" when unknown) and the security report (null
        // when not measured, as with an older DLL), only while connected.
        if (method == "getFlag" || method == "getSecurityReport") {
          const bool flag = method == "getFlag";
          const bool connected = vpn_status_ == "connected";
          std::thread([this, flag, connected, result = std::move(result)]() {
            std::string answer;
            if (connected) answer = flag ? dxcore_->GetFlag() : dxcore_->GetSecurityReport();
            if (flag && answer.empty()) answer = "xx";
            result->Success(answer.empty() ? flutter::EncodableValue()
                                           : flutter::EncodableValue(answer));
          }).detach();
          return;
        }

        if (method == "setAsnName") {
          dxcore_->SetAsnName();
          result->Success();
          return;
        }

        if (method == "setTimezone") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            auto tz_str = get_string_arg(m, "timezone");
            try {
              float tz = std::stof(tz_str);
              dxcore_->SetTimeZone(tz);
              result->Success(flutter::EncodableValue(true));
            } catch (...) {
              result->Error("INVALID_ARGUMENT", "timezone is invalid");
            }
          } else {
            result->Error("INVALID_ARGUMENT", "missing args");
          }
          return;
        }

        if (method == "getFlowLine") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            auto is_test_str = get_string_arg(m, "isTest");
            bool is_test = (is_test_str == "true" || is_test_str == "1");
            auto token = get_string_arg(m, "token");

            std::thread([this, is_test, token, result = std::move(result)]() mutable {
              try {
                std::string fl = dxcore_->GetFlowLine(is_test, token);
                result->Success(flutter::EncodableValue(fl));
              } catch (...) {
                result->Success(flutter::EncodableValue(std::string()));
              }
            }).detach();
          } else {
            result->Error("INVALID_ARGUMENT", "missing args");
          }
          return;
        }

        if (method == "getCachedFlowLine") {
          std::thread([this, result = std::move(result)]() mutable {
            try {
              std::string fl = dxcore_->GetCachedFlowLine();
              result->Success(flutter::EncodableValue(fl));
            } catch (...) {
              result->Error("GET_CACHED_FLOW_LINE_ERROR", "Failed to get cached flow line");
            }
          }).detach();
          return;
        }

        if (method == "decodeAndVerifyFlowline") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            auto flow_line = get_string_arg(m, "flowLine");
            if (!flow_line.empty()) {
              std::thread([this, flow_line, result = std::move(result)]() mutable {
                try {
                  std::string decoded = dxcore_->DecodeAndVerifyFlowline(flow_line);
                  result->Success(flutter::EncodableValue(decoded));
                } catch (...) {
                  result->Error("DECODE_VERIFY_FLOWLINE_ERROR", "Failed to decode and verify flowline");
                }
              }).detach();
            } else {
              result->Error("INVALID_ARGUMENT", "flowLine is missing or empty");
            }
          } else {
            result->Error("INVALID_ARGUMENT", "missing args");
          }
          return;
        }

        if (method == "setCacheDir") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            auto cache_dir = get_string_arg(m, "cacheDir");
            if (!cache_dir.empty()) {
              dxcore_->SetCacheDir(cache_dir);
              result->Success(flutter::EncodableValue(true));
            } else {
              result->Error("INVALID_ARGUMENT", "cacheDir is missing or empty");
            }
          } else {
            result->Error("INVALID_ARGUMENT", "missing args");
          }
          return;
        }

        if (method == "getSharedDirectory") {
          wchar_t env_buf[32767];
          DWORD n = GetEnvironmentVariableW(L"LOCALAPPDATA", env_buf, 32767);
          std::wstring shared_dir_w;
          if (n > 0 && n < 32767) {
            shared_dir_w = std::wstring(env_buf) + L"\\DefyxVPN\\defyx";
          } else {
            shared_dir_w = L"C:\\Windows\\Temp\\DefyxVPN\\defyx";
          }
          auto WideToUtf8 = [](const std::wstring& w) -> std::string {
            if (w.empty()) return std::string();
            int size = WideCharToMultiByte(CP_UTF8, 0, w.c_str(), -1, nullptr, 0, nullptr, nullptr);
            if (size <= 0) return std::string();
            std::string out;
            out.resize(size - 1);
            WideCharToMultiByte(CP_UTF8, 0, w.c_str(), -1, out.data(), size - 1, nullptr, nullptr);
            return out;
          };
          result->Success(flutter::EncodableValue(WideToUtf8(shared_dir_w)));
          return;
        }

        if (method == "clearVpnCache") {
          wchar_t env_buf[32767];
          DWORD n = GetEnvironmentVariableW(L"LOCALAPPDATA", env_buf, 32767);
          std::wstring cache_dir_w;
          if (n > 0 && n < 32767) {
            cache_dir_w = std::wstring(env_buf) + L"\\DefyxVPN\\defyx";
          } else {
            cache_dir_w = L"C:\\Windows\\Temp\\DefyxVPN\\defyx";
          }
          DeleteDirectoryContentsRecursive(cache_dir_w);
          CreateDirectoryW((std::wstring(cache_dir_w.substr(0, cache_dir_w.find_last_of(L"\\")))).c_str(), NULL);
          CreateDirectoryW(cache_dir_w.c_str(), NULL);
          result->Success(flutter::EncodableValue(true));
          return;
        }

        if (method == "setConnectionMethod") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            auto method_name = get_string_arg(m, "method");
            if (!method_name.empty()) {
              // dxcore_->SetConnectionMethod(method_name);
              result->Success(flutter::EncodableValue(true));
            } else {
              result->Error("INVALID_ARGUMENT", "method is missing or empty");
            }
          } else {
            result->Error("INVALID_ARGUMENT", "missing args");
          }
          return;
        }

        if (method == "startVPN") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            auto flow = get_string_arg(m, "flowLine");
            auto pattern = get_string_arg(m, "pattern");
            auto deepScan = get_string_arg(m, "deepScan");
            auto healthCheck = get_string_arg(m, "healthCheck");
            bool deep_scan = false;
            bool health_check = false;
            if (deepScan == "true") deep_scan = true;
            if (healthCheck == "true") health_check = true;
            

            wchar_t env_buf[32767];
            DWORD n = GetEnvironmentVariableW(L"LOCALAPPDATA", env_buf, 32767);
            std::wstring cache_dir_w;
            if (n > 0 && n < 32767) {
              cache_dir_w = std::wstring(env_buf) + L"\\DefyxVPN\\defyx";
              CreateDirectoryW((std::wstring(cache_dir_w.substr(0, cache_dir_w.find_last_of(L"\\")))).c_str(), NULL);
              CreateDirectoryW(cache_dir_w.c_str(), NULL);
            } else {
              cache_dir_w = L"C:\\Windows\\Temp\\DefyxVPN\\defyx";
              CreateDirectoryW(L"C:\\Windows\\Temp\\DefyxVPN", NULL);
              CreateDirectoryW(L"C:\\Windows\\Temp\\DefyxVPN\\defyx", NULL);
            }

            auto WideToUtf8 = [](const std::wstring& w) -> std::string {
              if (w.empty()) return std::string();
              int size = WideCharToMultiByte(CP_UTF8, 0, w.c_str(), -1, nullptr, 0, nullptr, nullptr);
              if (size <= 0) return std::string();
              std::string out;
              out.resize(size - 1);
              WideCharToMultiByte(CP_UTF8, 0, w.c_str(), -1, out.data(), size - 1, nullptr, nullptr);
              return out;
            };
            auto cache_dir = WideToUtf8(cache_dir_w);

            dxcore_->StartVPN(cache_dir, flow, pattern, deep_scan, health_check);

            {
              std::lock_guard<std::mutex> lock(status_mutex_);
              vpn_status_ = "connecting";
            }

            if (system_tray_) {
              system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
              system_tray_->UpdateTooltip(L"DefyxVPN - Connecting ...");
              system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connecting);
            }

            result->Success(flutter::EncodableValue(true));
          } else {
            result->Error("INVALID_ARGUMENT", "missing args");
          }
          return;
        }

        if (method == "nextStep") {
          const bool switching = dxcore_->NextStep() != 0;
          if (switching) {
            {
              std::lock_guard<std::mutex> lock(status_mutex_);
              vpn_status_ = "connecting";
            }

            if (system_tray_) {
              system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
              system_tray_->UpdateTooltip(L"DefyxVPN - Connecting ...");
              system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connecting);
            }
          }
          result->Success(flutter::EncodableValue(switching));
          return;
        }

        if (method == "stopVPN") {
          {
            std::lock_guard<std::mutex> lock(status_mutex_);
            vpn_status_ = "disconnecting";
          }

          if (system_tray_) {
            system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Disconnecting);
            system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
            system_tray_->UpdateTooltip(L"DefyxVPN - Disconnecting ...");
          }

          SendStatus();

          dxcore_->StopVPN();
          Sleep(50);

          {
            std::lock_guard<std::mutex> lock(status_mutex_);
            vpn_status_ = "disconnected";
          }

          if (system_tray_) {
            system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connect);
            system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Standby);
            system_tray_->UpdateTooltip(L"DefyxVPN - Disconnected");
          }

          SendStatus();
          result->Success(flutter::EncodableValue(true));
          return;
        }

        if (method == "startupDone") {
          PostMessage(window_handle_, WM_STARTUP_DONE, 0, 0);
          result->Success();
          return;
        }

        if (method == "isVPNPrepared") {
          result->Success(flutter::EncodableValue(true));
          return;
        }

        if (method == "verifyGateway") {
          if (!dxcore_->IsLoaded()) {
            result->Success(flutter::EncodableValue(false));
            return;
          }
          std::thread([this, result = std::move(result)]() mutable {
            bool ok = dxcore_->PerformGatewayHandshake();
            result->Success(flutter::EncodableValue(ok));
          }).detach();
          return;
        }

        if (method == "login") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            auto email = get_string_arg(m, "email");
            auto password = get_string_arg(m, "password");
            auto device = get_string_arg(m, "device");
            if (!email.empty() && !password.empty()) {
              std::thread([this, email, password, device, result = std::move(result)]() mutable {
                try {
                  std::string token = dxcore_->Login(email, password, device);
                  result->Success(flutter::EncodableValue(token));
                } catch (...) {
                  result->Error("LOGIN_ERROR", "Failed to login");
                }
              }).detach();
            } else {
              result->Error("INVALID_ARGUMENT", "email or password is missing or empty");
            }
          } else {
            result->Error("INVALID_ARGUMENT", "missing args");
          }
          return;
        }

        if (method == "loginByCode") {
          if (call.arguments() && std::holds_alternative<flutter::EncodableMap>(*call.arguments())) {
            auto m = std::get<flutter::EncodableMap>(*call.arguments());
            auto code = get_string_arg(m, "code");
            auto device = get_string_arg(m, "device");
            if (!code.empty()) {
              std::thread([this, code, device, result = std::move(result)]() mutable {
                try {
                  std::string token = dxcore_->LoginByCode(code, device);
                  result->Success(flutter::EncodableValue(token));
                } catch (...) {
                  result->Error("LOGIN_ERROR", "Failed to login by code");
                }
              }).detach();
            } else {
              result->Error("INVALID_ARGUMENT", "code is missing or empty");
            }
          } else {
            result->Error("INVALID_ARGUMENT", "missing args");
          }
          return;
        }

        result->NotImplemented();
      });
}

void VPNChannelHandler::SendStatus() {
  if (status_sink_) {
    flutter::EncodableMap m;
    m[flutter::EncodableValue("status")] = flutter::EncodableValue(vpn_status_);
    status_sink_->Success(flutter::EncodableValue(m));
  }
}

void VPNChannelHandler::HandlePingResult(int ping_value) {
  if (pending_ping_result_) {
    pending_ping_result_->Success(flutter::EncodableValue(ping_value));
    pending_ping_result_.reset();
  }
}

bool VPNChannelHandler::IsStateMessage(const std::string& message) {
  return message.rfind("Data: ", 0) == 0 ||
         message.find("VPN Service Destroyed") != std::string::npos;
}

void VPNChannelHandler::EnqueueProgress(const std::string& message) {
  std::lock_guard<std::mutex> lock(progress_mutex_);
  if (progress_queue_.size() < kMaxPendingProgress || IsStateMessage(message)) {
    progress_queue_.push_back(message);
  } else {
    ++progress_dropped_;
  }
  if (!progress_wake_posted_) {
    progress_wake_posted_ =
        PostMessage(window_handle_, WM_PROGRESS_RESULT, 0, 0) != FALSE;
  }
}

void VPNChannelHandler::DrainProgress() {
  bool more = true;
  while (more) {
    ProgressBatch batch;
    {
      std::lock_guard<std::mutex> lock(progress_mutex_);
      batch = TakeProgressLocked(kProgressBatch);
      progress_wake_posted_ = !progress_queue_.empty();
      more = progress_wake_posted_ &&
             PostMessage(window_handle_, WM_PROGRESS_RESULT, 0, 0) == FALSE;
    }
    SendProgress(batch);
  }
}

VPNChannelHandler::ProgressBatch VPNChannelHandler::TakeProgressLocked(
    size_t max_lines) {
  ProgressBatch batch;
  batch.dropped = progress_dropped_;
  progress_dropped_ = 0;
  while (!progress_queue_.empty() && batch.lines.size() < max_lines) {
    batch.lines.push_back(std::move(progress_queue_.front()));
    progress_queue_.pop_front();
  }
  return batch;
}

void VPNChannelHandler::SendProgress(const ProgressBatch& batch) {
  if (!progress_sink_) {
    return;
  }
  if (batch.dropped > 0) {
    progress_sink_->Success(flutter::EncodableValue(
        "[" + std::to_string(batch.dropped) +
        " log lines dropped: the core logged faster than the app could take them]"));
  }
  for (const std::string& message : batch.lines) {
    progress_sink_->Success(flutter::EncodableValue(message));
  }
}

void VPNChannelHandler::HandleStatusResult(const std::string& status) {
  ProgressBatch pending;
  {
    std::lock_guard<std::mutex> lock(progress_mutex_);
    pending = TakeProgressLocked(SIZE_MAX);
  }
  SendProgress(pending);
  if (status_sink_) {
    flutter::EncodableMap m;
    m[flutter::EncodableValue("status")] = flutter::EncodableValue(status);
    status_sink_->Success(flutter::EncodableValue(m));
  }
}

