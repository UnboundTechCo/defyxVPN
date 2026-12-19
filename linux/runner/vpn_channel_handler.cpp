#include "vpn_channel_handler.h"

#include <gst/gst.h>

#include <thread>
#include <chrono>
#include <cstring>
#include <filesystem>
#include <functional>
#include <string>
#include <system_error>

#include "defyx_core.h"
#include "proxy_manager.h"
#include "system_tray.h"

namespace
{

    constexpr int PING_TIMEOUT_MS = 5000;
    constexpr int FLAG_TIMEOUT_MS = 3000;
    constexpr const char *DEFAULT_FLAG = "xx";
    constexpr int DEFAULT_PING = 999;

    // audioplayers_linux throws a C string outside its try block when
    // GStreamer can't make a "playbin", which aborts the whole app ("terminate
    // called after throwing an instance of 'char const*'"). That happens when
    // no GStreamer plugins are found, e.g. the AppImage's bundled Ubuntu
    // libgstreamer looks for them only in Debian's path, so on Fedora or Arch
    // it finds none. Make the same check here so Dart can skip creating an
    // AudioPlayer instead of crashing.
    bool CanCreateAudioPlayer()
    {
        static const bool available = []
        {
            g_autoptr(GError) error = nullptr;
            if (!gst_init_check(nullptr, nullptr, &error))
            {
                defyx_core::LogMessage(std::string("GStreamer init failed, sound effects off: ") +
                                       (error ? error->message : "unknown error"));
                return false;
            }
            GstElement *playbin = gst_element_factory_make("playbin", nullptr);
            if (playbin == nullptr)
            {
                defyx_core::LogMessage("GStreamer has no playbin element, sound effects off");
                return false;
            }
            gst_object_unref(gst_object_ref_sink(playbin));
            return true;
        }();
        return available;
    }

    std::string LookupString(FlValue *map, const char *key)
    {
        if (map == nullptr || fl_value_get_type(map) != FL_VALUE_TYPE_MAP)
        {
            return {};
        }
        FlValue *value = fl_value_lookup_string(map, key);
        if (value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_STRING)
        {
            return fl_value_get_string(value);
        }
        return {};
    }

    void FinishWithResponse(FlMethodCall *method_call, FlMethodResponse *response)
    {
        if (method_call == nullptr || response == nullptr)
        {
            g_warning("FinishWithResponse called with null parameters");
            return;
        }

        g_autoptr(GError) error = nullptr;
        if (!fl_method_call_respond(method_call, response, &error))
        {
            g_warning("Failed to send Flutter response: %s", error ? error->message : "unknown error");
        }
    }

    void FinishWithSuccess(FlMethodCall *method_call, FlValue *result)
    {
        g_autoptr(FlMethodResponse) response =
            FL_METHOD_RESPONSE(fl_method_success_response_new(result));
        FinishWithResponse(method_call, response);
    }

    void FinishWithBool(FlMethodCall *method_call, bool value)
    {
        FinishWithSuccess(method_call, fl_value_new_bool(value));
    }

    void FinishWithString(FlMethodCall *method_call, const std::string &value)
    {
        FinishWithSuccess(method_call, fl_value_new_string(value.c_str()));
    }

    void FinishWithInt(FlMethodCall *method_call, int64_t value)
    {
        FinishWithSuccess(method_call, fl_value_new_int(value));
    }

    void FinishWithNull(FlMethodCall *method_call)
    {
        FinishWithSuccess(method_call, fl_value_new_null());
    }

    void FinishWithError(FlMethodCall *method_call,
                         const char *code,
                         const char *message)
    {
        g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(
            fl_method_error_response_new(code, message, nullptr));
        FinishWithResponse(method_call, response);
    }

    void FinishNotImplemented(FlMethodCall *method_call)
    {
        g_autoptr(FlMethodResponse) response =
            FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
        FinishWithResponse(method_call, response);
    }

    // A method call kept until its answer, worked out in the background, is
    // delivered on the main loop.
    struct AsyncCallTask
    {
        FlMethodCall *method_call;

        AsyncCallTask(FlMethodCall *call) : method_call(call)
        {
            g_object_ref(method_call);
        }

        ~AsyncCallTask()
        {
            if (method_call)
            {
                g_object_unref(method_call);
            }
        }
    };

    using AsyncPingTask = AsyncCallTask;
    using AsyncFlagTask = AsyncCallTask;
    using AsyncGatewayTask = AsyncCallTask;

    gboolean DeliverPingResult(gpointer user_data)
    {
        auto *data = static_cast<std::pair<AsyncPingTask *, int> *>(user_data);
        auto *task = data->first;
        int ping_result = data->second;

        FinishWithInt(task->method_call, static_cast<int64_t>(ping_result));

        delete task;
        delete data;
        return FALSE;
    }

    gboolean DeliverFlagResult(gpointer user_data)
    {
        auto *data = static_cast<std::pair<AsyncFlagTask *, std::string> *>(user_data);
        auto *task = data->first;
        std::string flag_result = data->second;

        FinishWithString(task->method_call, flag_result);

        delete task;
        delete data;
        return FALSE;
    }

    void ExecutePingInBackground(AsyncPingTask *task)
    {
        int ping_result = DEFAULT_PING;

        try
        {
            auto start_time = std::chrono::steady_clock::now();
            long long core_ping = defyx_core::MeasurePing();
            auto end_time = std::chrono::steady_clock::now();
            auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(end_time - start_time);

            if (duration.count() > PING_TIMEOUT_MS)
            {
                ping_result = DEFAULT_PING;
            }
            else if (core_ping <= 0)
            {
                ping_result = DEFAULT_PING;
            }
            else if (core_ping > 9999)
            {
                ping_result = 9999;
            }
            else
            {
                ping_result = static_cast<int>(core_ping);
            }
        }
        catch (...)
        {
            ping_result = DEFAULT_PING;
        }

        auto *result_data = new std::pair<AsyncPingTask *, int>(task, ping_result);
        g_idle_add(DeliverPingResult, result_data);
    }

    gboolean DeliverGatewayResult(gpointer user_data)
    {
        auto *data = static_cast<std::pair<AsyncGatewayTask *, bool> *>(user_data);
        auto *task = data->first;
        bool result = data->second;
        FinishWithBool(task->method_call, result);
        delete task;
        delete data;
        return FALSE;
    }

    void ExecuteGatewayHandshakeInBackground(AsyncGatewayTask *task)
    {
        bool ok = false;
        try
        {
            ok = defyx_core::PerformGatewayHandshake();
        }
        catch (...) {}
        auto *result_data = new std::pair<AsyncGatewayTask *, bool>(task, ok);
        g_idle_add(DeliverGatewayResult, result_data);
    }

    void ExecuteFlagInBackground(AsyncFlagTask *task)
    {
        std::string flag_result = DEFAULT_FLAG;

        try
        {
            auto start_time = std::chrono::steady_clock::now();
            std::string core_flag = defyx_core::GetFlag();
            auto end_time = std::chrono::steady_clock::now();
            auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(end_time - start_time);

            if (duration.count() > FLAG_TIMEOUT_MS)
            {
                flag_result = DEFAULT_FLAG;
            }
            else if (core_flag.empty() || core_flag.length() > 10)
            {
                flag_result = DEFAULT_FLAG;
            }
            else
            {
                flag_result = core_flag;
            }
        }
        catch (...)
        {
            flag_result = DEFAULT_FLAG;
        }

        auto *result_data = new std::pair<AsyncFlagTask *, std::string>(task, flag_result);
        g_idle_add(DeliverFlagResult, result_data);
    }

    gboolean DeliverSecurityReport(gpointer user_data)
    {
        auto *data = static_cast<std::pair<AsyncCallTask *, std::string> *>(user_data);
        // Empty when the library is too old to measure: null, nothing measured.
        if (data->second.empty())
            FinishWithNull(data->first->method_call);
        else
            FinishWithString(data->first->method_call, data->second);
        delete data->first;
        delete data;
        return FALSE;
    }

    // The core's probes take seconds, so they run off the main loop.
    void ExecuteSecurityReportInBackground(AsyncCallTask *task)
    {
        std::string report;
        try
        {
            report = defyx_core::GetSecurityReport();
        }
        catch (...) {}
        g_idle_add(DeliverSecurityReport, new std::pair<AsyncCallTask *, std::string>(task, report));
    }

    struct AsyncLoginTask
    {
        FlMethodCall *method_call;
        std::string token;

        AsyncLoginTask(FlMethodCall *call) : method_call(call)
        {
            g_object_ref(method_call);
        }

        ~AsyncLoginTask()
        {
            if (method_call)
            {
                g_object_unref(method_call);
            }
        }
    };

    gboolean DeliverLoginResult(gpointer user_data)
    {
        auto *task = static_cast<AsyncLoginTask *>(user_data);
        FinishWithString(task->method_call, task->token);
        delete task;
        return FALSE;
    }

    void RunLoginInBackground(FlMethodCall *method_call, std::function<std::string()> login)
    {
        auto *task = new AsyncLoginTask(method_call);
        std::thread([task, login = std::move(login)]()
                    {
            try
            {
                task->token = login();
            }
            catch (...)
            {
                task->token.clear();
            }
            g_idle_add(DeliverLoginResult, task); })
            .detach();
    }

} // namespace

VPNChannelHandler::VPNChannelHandler(FlBinaryMessenger *messenger,
                                     GtkWindow * /*window*/,
                                     SystemTray *system_tray)
    : messenger_(messenger),
      system_tray_(system_tray),
      vpn_status_("disconnected"),
      method_channel_(nullptr),
      status_channel_(nullptr),
      progress_channel_(nullptr),
      status_listening_(false),
      progress_listening_(false) {}

VPNChannelHandler::~VPNChannelHandler()
{
    is_active_ = false;

    if (method_channel_)
    {
        g_object_unref(method_channel_);
        method_channel_ = nullptr;
    }
    if (status_channel_)
    {
        g_object_unref(status_channel_);
        status_channel_ = nullptr;
    }
    if (progress_channel_)
    {
        g_object_unref(progress_channel_);
        progress_channel_ = nullptr;
    }
}

void VPNChannelHandler::SetupChannels()
{
    defyx_core::LogMessage("VPNChannelHandler::SetupChannels called");
    SetupStatusChannel();
    SetupProgressChannel();
    SetupMethodChannel();
    defyx_core::LogMessage("VPNChannelHandler::SetupChannels completed");
}

void VPNChannelHandler::InvokeMethod(const std::string &method, FlValue *args)
{
    if (method_channel_ == nullptr)
    {
        if (args != nullptr)
            fl_value_unref(args);
        return;
    }
    fl_method_channel_invoke_method(method_channel_, method.c_str(), args,
                                    nullptr, nullptr, nullptr);
    if (args != nullptr)
        fl_value_unref(args);
}

void VPNChannelHandler::SetupStatusChannel()
{
    g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
    status_channel_ = fl_event_channel_new(
        messenger_, "com.defyx.vpn_events", FL_METHOD_CODEC(codec));
    fl_event_channel_set_stream_handlers(status_channel_, StatusListen,
                                         StatusCancel, this, nullptr);
}

void VPNChannelHandler::SetupProgressChannel()
{
    g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
    progress_channel_ = fl_event_channel_new(
        messenger_, "com.defyx.progress_events", FL_METHOD_CODEC(codec));
    fl_event_channel_set_stream_handlers(progress_channel_, ProgressListen,
                                         ProgressCancel, this, nullptr);
}

void VPNChannelHandler::SetupMethodChannel()
{
    g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
    method_channel_ = fl_method_channel_new(messenger_, "com.defyx.vpn",
                                            FL_METHOD_CODEC(codec));
    fl_method_channel_set_method_call_handler(method_channel_, HandleMethodCall,
                                              this, nullptr);
}

FlMethodErrorResponse *VPNChannelHandler::StatusListen(FlEventChannel *channel,
                                                       FlValue *args,
                                                       gpointer user_data)
{
    VPNChannelHandler *self = static_cast<VPNChannelHandler *>(user_data);
    self->status_listening_ = true;
    defyx_core::LogMessage("VPNChannelHandler: Status event stream - OnListen");
    self->SendStatus("disconnected");
    return nullptr;
}

FlMethodErrorResponse *VPNChannelHandler::StatusCancel(FlEventChannel *channel,
                                                       FlValue *args,
                                                       gpointer user_data)
{
    VPNChannelHandler *self = static_cast<VPNChannelHandler *>(user_data);
    self->status_listening_ = false;
    return nullptr;
}

FlMethodErrorResponse *VPNChannelHandler::ProgressListen(FlEventChannel *channel,
                                                         FlValue *args,
                                                         gpointer user_data)
{
    VPNChannelHandler *self = static_cast<VPNChannelHandler *>(user_data);
    self->progress_listening_ = true;
    defyx_core::LogMessage("VPNChannelHandler: Progress event stream - OnListen");

    defyx_core::RegisterProgressHandler([self](std::string msg)
                                        {
    if (!self->is_active_) return;
    
    g_idle_add([](gpointer data) -> gboolean {
      auto* msg_data = static_cast<std::pair<VPNChannelHandler*, std::string>*>(data);
      msg_data->first->HandleProgressMessage(msg_data->second);
      delete msg_data;
      return FALSE;
    }, new std::pair<VPNChannelHandler*, std::string>(self, msg)); });

    defyx_core::EnableVerboseLogs(true);
    return nullptr;
}

FlMethodErrorResponse *VPNChannelHandler::ProgressCancel(FlEventChannel *channel,
                                                         FlValue *args,
                                                         gpointer user_data)
{
    VPNChannelHandler *self = static_cast<VPNChannelHandler *>(user_data);
    self->progress_listening_ = false;
    defyx_core::RegisterProgressHandler(nullptr);
    defyx_core::EnableVerboseLogs(false);
    return nullptr;
}

void VPNChannelHandler::SetVPNStatus(const std::string &status)
{
    std::lock_guard<std::mutex> lock(status_mutex_);
    vpn_status_ = status;
}

void VPNChannelHandler::SendStatus(const std::string &status)
{
    if (!status_listening_ || status_channel_ == nullptr)
    {
        return;
    }
    g_autoptr(FlValue) payload = fl_value_new_map();
    fl_value_set_string_take(payload, "status", fl_value_new_string(status.c_str()));
    g_autoptr(GError) error = nullptr;
    if (!fl_event_channel_send(status_channel_, payload, nullptr, &error))
    {
        g_warning("Failed to send status event: %s", error->message);
    }
}

void VPNChannelHandler::SendProgress(const std::string &message)
{
    if (!progress_listening_ || progress_channel_ == nullptr)
    {
        return;
    }
    g_autoptr(FlValue) value = fl_value_new_string(message.c_str());
    g_autoptr(GError) error = nullptr;
    if (!fl_event_channel_send(progress_channel_, value, nullptr, &error))
    {
        g_warning("Failed to send progress event: %s", error->message);
    }
}

void VPNChannelHandler::HandleProgressMessage(const std::string &msg)
{
    if (!is_active_)
        return;

    SendProgress(msg);

    if (msg.find("Data: VPN connected") != std::string::npos)
    {
        {
            std::lock_guard<std::mutex> lock(status_mutex_);
            vpn_status_ = "connected";
        }
        SendStatus(vpn_status_);

        if (system_tray_)
        {
            system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connected);
            system_tray_->UpdateTooltip("DefyxVPN - Connected");
            system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Disconnect);
        }

        if (system_tray_ && system_tray_->GetSystemProxy())
        {
            proxy::ProxyConfig config;
            config.host = "127.0.0.1";
            config.port = 5000;
            config.scheme = "socks5";
            proxy::ApplySystemProxyAsync(config);
        }
    }
    else if (msg.find("Data: VPN failed") != std::string::npos)
    {
        {
            std::lock_guard<std::mutex> lock(status_mutex_);
            vpn_status_ = "disconnected";
        }

        if (system_tray_)
        {
            system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Failed);
            system_tray_->UpdateTooltip("DefyxVPN - Error");
            system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Error);
        }

        if (system_tray_ && system_tray_->GetSystemProxy())
        {
            proxy::ResetSystemProxyAsync();
        }

        SendStatus(vpn_status_);
    }
    else if (msg.find("Data: VPN stopped") != std::string::npos ||
             msg.find("Data: VPN cancelled") != std::string::npos)
    {
        {
            std::lock_guard<std::mutex> lock(status_mutex_);
            vpn_status_ = "disconnected";
        }

        if (system_tray_)
        {
            system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Standby);
            system_tray_->UpdateTooltip("DefyxVPN - Disconnected");
            system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connect);
        }

        if (system_tray_ && system_tray_->GetSystemProxy())
        {
            proxy::ResetSystemProxyAsync();
        }

        SendStatus(vpn_status_);
    }
}

void VPNChannelHandler::HandleMethodCall(FlMethodChannel *channel,
                                         FlMethodCall *method_call,
                                         gpointer user_data)
{
    VPNChannelHandler *self = static_cast<VPNChannelHandler *>(user_data);
    const gchar *method = fl_method_call_get_name(method_call);
    
    // Log every method call with details
    std::string methodName = method ? method : "NULL";
    defyx_core::LogMessage(std::string("VPN MethodCall received: ") + methodName);

    try
    {
        if (strcmp(method, "connect") == 0)
        {
            self->SetVPNStatus("connected");
            self->SendStatus("connected");
            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "disconnect") == 0)
        {
            {
                std::lock_guard<std::mutex> lock(self->status_mutex_);
                self->vpn_status_ = "disconnecting";
            }

            if (self->system_tray_)
            {
                self->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Disconnecting);
                self->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
                self->system_tray_->UpdateTooltip("DefyxVPN - Disconnecting ...");
            }

            self->SendStatus("disconnecting");

            defyx_core::StopVPN();
            defyx_core::Stop();
            std::this_thread::sleep_for(std::chrono::milliseconds(50));

            {
                std::lock_guard<std::mutex> lock(self->status_mutex_);
                self->vpn_status_ = "disconnected";
            }

            if (self->system_tray_)
            {
                self->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Standby);
                self->system_tray_->UpdateTooltip("DefyxVPN - Disconnected");
                self->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connect);
            }

            if (self->system_tray_ && self->system_tray_->GetSystemProxy())
            {
                proxy::ResetSystemProxyAsync();
            }

            self->SendStatus("disconnected");
            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "prepareVPN") == 0 || strcmp(method, "grantVpnPermission") == 0)
        {
            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "startTun2socks") == 0 || strcmp(method, "stopTun2Socks") == 0)
        {
            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "isVpnModeEnabled") == 0)
        {
            FinishWithBool(method_call, self->system_tray_ && self->system_tray_->GetVPNMode());
        }
        else if (strcmp(method, "startTunnel") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            defyx_core::SetSplitTunnel(LookupString(args, "mode"), LookupString(args, "rules"), LookupString(args, "apps"));
            defyx_core::SetTunnelDNS(LookupString(args, "dns"));
            FinishWithBool(method_call, defyx_core::StartTunnel());
        }
        else if (strcmp(method, "getTunnelDns") == 0)
        {
            FinishWithString(method_call, defyx_core::GetTunnelDNS());
        }
        else if (strcmp(method, "stopTunnel") == 0)
        {
            defyx_core::StopTunnel();
            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "getVpnStatus") == 0)
        {
            std::string status;
            {
                std::lock_guard<std::mutex> lock(self->status_mutex_);
                status = self->vpn_status_;
            }
            FinishWithString(method_call, status);
        }
        else if (strcmp(method, "isTunnelRunning") == 0)
        {
            std::string status;
            {
                std::lock_guard<std::mutex> lock(self->status_mutex_);
                status = self->vpn_status_;
            }
            FinishWithBool(method_call, status == "connected");
        }
        else if (strcmp(method, "calculatePing") == 0)
        {
            auto *ping_task = new AsyncPingTask(method_call);
            std::thread(ExecutePingInBackground, ping_task).detach();
        }
        else if (strcmp(method, "getFlag") == 0)
        {
            auto *flag_task = new AsyncFlagTask(method_call);
            std::thread(ExecuteFlagInBackground, flag_task).detach();
        }
        else if (strcmp(method, "getSecurityReport") == 0)
        {
            std::thread(ExecuteSecurityReportInBackground, new AsyncCallTask(method_call)).detach();
        }
        else if (strcmp(method, "setAsnName") == 0)
        {
            defyx_core::SetAsnName();
            FinishWithNull(method_call);
        }
        else if (strcmp(method, "setTimezone") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string tz_string = LookupString(args, "timezone");
            if (!tz_string.empty())
            {
                try
                {
                    float tz = std::stof(tz_string);
                    defyx_core::SetTimeZone(tz);
                    FinishWithBool(method_call, true);
                    return;
                }
                catch (...)
                {
                    // Fall through to error
                }
            }
            FinishWithError(method_call, "INVALID_ARGUMENT", "timezone missing or invalid");
        }
        else if (strcmp(method, "getFlowLine") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string is_test_str = LookupString(args, "isTest");
            std::string token = LookupString(args, "token");
            bool is_test = (is_test_str == "true" || is_test_str == "1");
            std::string flowLine = defyx_core::GetFlowLine(is_test, token);
            // Keep empty as empty: an empty string here must not be treated as a
            // valid flowline by the Dart side, or it overwrites good cached data.
            FinishWithString(method_call, flowLine);
        }
        else if (strcmp(method, "getCachedFlowLine") == 0)
        {
            std::string flowLine = defyx_core::GetCachedFlowLine();
            FinishWithString(method_call, flowLine);
        }
        else if (strcmp(method, "decodeAndVerifyFlowline") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string flowLine = LookupString(args, "flowLine");
            if (!flowLine.empty())
            {
                std::string decodedFlowLine = defyx_core::DecodeAndVerifyFlowline(flowLine);
                FinishWithString(method_call, decodedFlowLine);
            }
            else
            {
                FinishWithError(method_call, "INVALID_ARGUMENT", "flowLine parameter missing");
            }
        }
        else if (strcmp(method, "setConnectionMethod") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string method_name = LookupString(args, "method");
            if (!method_name.empty())
            {
                defyx_core::SetConnectionMethod(method_name);
                FinishWithBool(method_call, true);
            }
            else
            {
                FinishWithError(method_call, "INVALID_ARGUMENT", "method parameter missing");
            }
        }
        else if (strcmp(method, "setCacheDir") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string cache_dir = LookupString(args, "cacheDir");
            if (!cache_dir.empty())
            {
                defyx_core::SetCacheDir(cache_dir);
                FinishWithBool(method_call, true);
            }
            else
            {
                FinishWithError(method_call, "INVALID_ARGUMENT", "cacheDir parameter missing");
            }
        }
        else if (strcmp(method, "getSharedDirectory") == 0)
        {
            FinishWithString(method_call, "/tmp/defyx");
        }
        else if (strcmp(method, "startVPN") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string flow = LookupString(args, "flowLine");
            std::string pattern = LookupString(args, "pattern");
            std::string deepScanStr = LookupString(args, "deepScan");
            std::string healthCheckStr = LookupString(args, "healthCheck");
            bool deepScan = (deepScanStr == "true" || deepScanStr == "1");
            bool healthCheck = (healthCheckStr == "true" || healthCheckStr == "1");

            std::string cache_dir = "/tmp/defyx";
            std::error_code ec;
            std::filesystem::create_directories(cache_dir, ec);

            defyx_core::StartVPN(cache_dir, flow, pattern, deepScan, healthCheck);

            {
                std::lock_guard<std::mutex> lock(self->status_mutex_);
                self->vpn_status_ = "connecting";
            }

            if (self->system_tray_)
            {
                self->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
                self->system_tray_->UpdateTooltip("DefyxVPN - Connecting ...");
                self->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connecting);
            }

            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "nextStep") == 0)
        {
            const bool switching = defyx_core::NextStep();
            if (switching)
            {
                {
                    std::lock_guard<std::mutex> lock(self->status_mutex_);
                    self->vpn_status_ = "connecting";
                }

                if (self->system_tray_)
                {
                    self->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
                    self->system_tray_->UpdateTooltip("DefyxVPN - Connecting ...");
                    self->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connecting);
                }
            }
            FinishWithBool(method_call, switching);
        }
        else if (strcmp(method, "stopVPN") == 0)
        {
            {
                std::lock_guard<std::mutex> lock(self->status_mutex_);
                self->vpn_status_ = "disconnecting";
            }

            if (self->system_tray_)
            {
                self->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Disconnecting);
                self->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Connecting);
                self->system_tray_->UpdateTooltip("DefyxVPN - Disconnecting ...");
            }

            self->SendStatus("disconnecting");

            defyx_core::StopVPN();
            std::this_thread::sleep_for(std::chrono::milliseconds(50));

            {
                std::lock_guard<std::mutex> lock(self->status_mutex_);
                self->vpn_status_ = "disconnected";
            }

            if (self->system_tray_)
            {
                self->system_tray_->UpdateConnectionStatus(SystemTray::ConnectionStatus::Connect);
                self->system_tray_->UpdateIcon(SystemTray::TrayIconStatus::Standby);
                self->system_tray_->UpdateTooltip("DefyxVPN - Disconnected");
            }

            self->SendStatus("disconnected");
            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "isVPNPrepared") == 0)
        {
            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "setSystemProxy") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string host = LookupString(args, "host");
            std::string scheme = LookupString(args, "scheme");
            std::string no_proxy = LookupString(args, "noProxy");
            int port = 0;

            if (args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_MAP)
            {
                FlValue *value = fl_value_lookup_string(args, "port");
                if (value != nullptr)
                {
                    if (fl_value_get_type(value) == FL_VALUE_TYPE_INT)
                    {
                        port = static_cast<int>(fl_value_get_int(value));
                    }
                    else if (fl_value_get_type(value) == FL_VALUE_TYPE_STRING)
                    {
                        port = std::atoi(fl_value_get_string(value));
                    }
                }
            }

            if (host.empty() || port <= 0 || port > 65535)
            {
                FinishWithError(method_call, "INVALID_ARGUMENT", "Invalid host or port");
                return;
            }

            proxy::ProxyConfig config;
            config.host = host;
            config.port = port;
            config.scheme = scheme.empty() ? "http" : scheme;
            config.no_proxy = no_proxy;
            bool ok = proxy::ApplySystemProxy(config);
            FinishWithBool(method_call, ok);
        }
        else if (strcmp(method, "resetSystemProxy") == 0)
        {
            proxy::ResetSystemProxy();
            FinishWithBool(method_call, true);
        }
        else if (strcmp(method, "verifyGateway") == 0)
        {
            auto *gateway_task = new AsyncGatewayTask(method_call);
            std::thread(ExecuteGatewayHandshakeInBackground, gateway_task).detach();
        }
        else if (strcmp(method, "login") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string email = LookupString(args, "email");
            std::string password = LookupString(args, "password");
            if (email.empty() || password.empty())
            {
                FinishWithError(method_call, "INVALID_ARGUMENT", "email or password is missing or empty");
                return;
            }
            std::string device = LookupString(args, "device");
            RunLoginInBackground(method_call, [email, password, device]()
                                 { return defyx_core::Login(email, password, device); });
        }
        else if (strcmp(method, "loginByCode") == 0)
        {
            FlValue *args = fl_method_call_get_args(method_call);
            std::string code = LookupString(args, "code");
            if (code.empty())
            {
                FinishWithError(method_call, "INVALID_ARGUMENT", "code is missing or empty");
                return;
            }
            std::string device = LookupString(args, "device");
            RunLoginInBackground(method_call, [code, device]()
                                 { return defyx_core::LoginByCode(code, device); });
        }
        else if (strcmp(method, "canPlayAudio") == 0)
        {
            FinishWithBool(method_call, CanCreateAudioPlayer());
        }
        else
        {
            FinishNotImplemented(method_call);
        }
    }
    catch (const std::exception &e)
    {
        FinishWithError(method_call, "INTERNAL_ERROR", "Method execution failed");
    }
    catch (...)
    {
        FinishWithError(method_call, "INTERNAL_ERROR", "Unknown error occurred");
    }
}
