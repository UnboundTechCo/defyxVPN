#pragma once

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <functional>
#include <memory>
#include <string>
#include <mutex>
#include <atomic>

class SystemTray;

class VPNChannelHandler
{
public:
    VPNChannelHandler(FlBinaryMessenger *messenger,
                      GtkWindow *window,
                      SystemTray *system_tray);
    ~VPNChannelHandler();

    void SetupChannels();

    std::string GetVPNStatus() const { return vpn_status_; }
    void SetVPNStatus(const std::string &status);

    void HandleProgressMessage(const std::string &message);
    void SendStatus(const std::string &status);
    void SendProgress(const std::string &message);

    // Invoke a method on the Dart side using the SINGLE persistent method
    // channel. Creating throwaway FlMethodChannel objects on "com.defyx.vpn"
    // re-registers (and on unref, removes) the messenger's handler for that
    // channel name, which silently kills HandleMethodCall. Always invoke
    // through this helper instead. Takes ownership of `args` (may be nullptr).
    void InvokeMethod(const std::string &method, FlValue *args = nullptr);

private:
    static void HandleMethodCall(FlMethodChannel *channel,
                                 FlMethodCall *method_call,
                                 gpointer user_data);
    static FlMethodErrorResponse *StatusListen(FlEventChannel *channel,
                                               FlValue *args,
                                               gpointer user_data);
    static FlMethodErrorResponse *StatusCancel(FlEventChannel *channel,
                                               FlValue *args,
                                               gpointer user_data);
    static FlMethodErrorResponse *ProgressListen(FlEventChannel *channel,
                                                 FlValue *args,
                                                 gpointer user_data);
    static FlMethodErrorResponse *ProgressCancel(FlEventChannel *channel,
                                                 FlValue *args,
                                                 gpointer user_data);

    void SetupStatusChannel();
    void SetupProgressChannel();
    void SetupMethodChannel();
    bool UpdateTrayState(const std::string &status);
    // Passes on what method_call tells or asks the core beside the commands,
    // and answers it; false for any other call.
    static bool TellCore(FlMethodCall *method_call);

    FlBinaryMessenger *messenger_;
    SystemTray *system_tray_;

    std::string vpn_status_;
    std::mutex status_mutex_;
    std::atomic<bool> is_active_{true};

    FlMethodChannel *method_channel_;
    FlEventChannel *status_channel_;
    FlEventChannel *progress_channel_;

    bool status_listening_;
    bool progress_listening_;
};
