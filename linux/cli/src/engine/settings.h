#pragma once

#include <functional>
#include <mutex>
#include <string>
#include <vector>

#include "common/json.h"
#include "engine/methods.h"

namespace defyx_cli {

// How the connection reaches the device's apps.
constexpr const char* kModeProxy = "proxy";  // Apps use the core's proxy.
constexpr const char* kModeTunnel = "tun";   // All traffic; needs root.

struct Settings {
  std::string mode = kModeProxy;
  // Tries each method longer, for networks that let little through.
  bool deep_scan = false;
  // Lets the core share what it finds of each method's server with Defyx
  // (the app's analytics consent). Off unless the user turns it on.
  bool reports = false;
  // Connects as soon as the daemon starts.
  bool auto_connect = false;
  // The user's order and switches; empty until the user changes one.
  std::vector<MethodChoice> methods;

  Json ToJson() const;
  static Settings FromJson(const Json& json);
};

// Changes one setting by its CLI name ("mode", "deep-scan", "reports",
// "auto-connect"). Returns an error to show, or empty when it was set.
std::string SetSetting(Settings& settings, const std::string& key,
                       const std::string& value);

// Settings kept in a file, safe to use from any thread.
class SettingsStore {
 public:
  explicit SettingsStore(std::string path);

  Settings Get() const;
  // Changes the settings and saves them. False when they couldn't be saved.
  bool Update(const std::function<void(Settings&)>& change);

 private:
  const std::string path_;
  mutable std::mutex mutex_;
  Settings settings_;
};

}  // namespace defyx_cli
