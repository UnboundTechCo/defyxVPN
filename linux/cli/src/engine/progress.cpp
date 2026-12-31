#include "engine/progress.h"

#include <cstdlib>
#include <utility>
#include <vector>

namespace defyx_cli {
namespace {

bool StartsWith(const std::string& text, const std::string& prefix) {
  return text.compare(0, prefix.size(), prefix) == 0;
}

// Lines that carry a value after their prefix.
const std::vector<std::pair<std::string, CoreEvent>> kValues = {
    {"Data: Config label: ", CoreEvent::kMethod},
    {"Data: Config index: ", CoreEvent::kStep},
    {"Data: Config Numbers: ", CoreEvent::kSteps},
};

// Lines that are an event by their prefix alone.
const std::vector<std::pair<std::string, CoreEvent>> kEvents = {
    {"Data: VPN connected", CoreEvent::kConnected},
    {"Data: VPN connecting", CoreEvent::kConnecting},
    {"Data: VPN failed", CoreEvent::kFailed},
    {"Data: VPN cancelled", CoreEvent::kCancelled},
    {"Data: VPN stopped", CoreEvent::kStopped},
    {"Data: VPN group failed", CoreEvent::kGroupFailed},
    {"Data: Token expired", CoreEvent::kTokenExpired},
};

}  // namespace

Progress ParseProgress(const std::string& line) {
  Progress progress;
  for (const auto& [prefix, event] : kValues) {
    if (!StartsWith(line, prefix)) continue;
    progress.event = event;
    progress.text = line.substr(prefix.size());
    progress.number = std::atoi(progress.text.c_str());
    return progress;
  }
  for (const auto& [prefix, event] : kEvents) {
    if (StartsWith(line, prefix)) {
      progress.event = event;
      return progress;
    }
  }
  return progress;
}

}  // namespace defyx_cli
