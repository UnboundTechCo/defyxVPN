#pragma once

#include <string>

namespace defyx_cli {

// What a progress line of the core says, as far as the CLI acts on it.
enum class CoreEvent {
  kNone,
  kConnecting,   // An attempt or a move started.
  kConnected,    // The proxy is up.
  kFailed,       // Every method failed.
  kCancelled,    // The attempt was stopped.
  kStopped,      // The proxy went down.
  kGroupFailed,  // One method failed; the next is tried.
  kTokenExpired, // The premium token was refused.
  kMethod,       // The method tried now: text.
  kStep,         // Its place among the methods: number.
  kSteps,        // How many methods there are: number.
};

struct Progress {
  CoreEvent event = CoreEvent::kNone;
  std::string text;
  int number = 0;
};

// Reads one progress line ("Data: VPN connected", "Data: Config label: X").
Progress ParseProgress(const std::string& line);

}  // namespace defyx_cli
