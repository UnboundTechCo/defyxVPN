#include "engine/settings.h"

#include "common/files.h"

namespace defyx_cli {
namespace {

// "on"/"off" and the like as a switch; false in ok when it is neither.
bool ParseSwitch(const std::string& value, bool& ok) {
  ok = true;
  if (value == "on" || value == "true" || value == "yes" || value == "1") {
    return true;
  }
  if (value == "off" || value == "false" || value == "no" || value == "0") {
    return false;
  }
  ok = false;
  return false;
}

}  // namespace

Json Settings::ToJson() const {
  Json choices = Json::array();
  for (const MethodChoice& choice : methods) {
    choices.push_back({{"label", choice.label}, {"enabled", choice.enabled}});
  }
  return {{"mode", mode},
          {"deep_scan", deep_scan},
          {"reports", reports},
          {"auto_connect", auto_connect},
          {"methods", choices}};
}

Settings Settings::FromJson(const Json& json) {
  Settings settings;
  if (!json.is_object()) return settings;
  const std::string mode = json.value("mode", std::string(kModeProxy));
  settings.mode = mode == kModeTunnel ? kModeTunnel : kModeProxy;
  settings.deep_scan = json.value("deep_scan", false);
  settings.reports = json.value("reports", false);
  settings.auto_connect = json.value("auto_connect", false);
  const auto methods = json.find("methods");
  if (methods == json.end() || !methods->is_array()) return settings;
  for (const Json& choice : *methods) {
    if (!choice.is_object()) continue;
    const std::string label = choice.value("label", std::string());
    if (!label.empty()) {
      settings.methods.push_back({label, choice.value("enabled", false)});
    }
  }
  return settings;
}

std::string SetSetting(Settings& settings, const std::string& key,
                       const std::string& value) {
  if (key == "mode") {
    if (value != kModeProxy && value != kModeTunnel) {
      return "mode is proxy or tun";
    }
    settings.mode = value;
    return {};
  }
  bool* target = key == "deep-scan"      ? &settings.deep_scan
                 : key == "reports"      ? &settings.reports
                 : key == "auto-connect" ? &settings.auto_connect
                                         : nullptr;
  if (!target) return "unknown setting: " + key;
  bool ok = false;
  const bool on = ParseSwitch(value, ok);
  if (!ok) return key + " is on or off";
  *target = on;
  return {};
}

SettingsStore::SettingsStore(std::string path)
    : path_(std::move(path)),
      settings_(Settings::FromJson(ReadJsonFile(path_))) {}

Settings SettingsStore::Get() const {
  std::lock_guard<std::mutex> lock(mutex_);
  return settings_;
}

bool SettingsStore::Update(const std::function<void(Settings&)>& change) {
  std::lock_guard<std::mutex> lock(mutex_);
  change(settings_);
  return WriteJsonFile(path_, settings_.ToJson());
}

}  // namespace defyx_cli
