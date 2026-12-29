#pragma once

#include <string>

namespace defyx_cli {

struct DaemonOptions {
  // The core library; empty to look in the usual places.
  std::string core;
  // The control socket; empty for the usual one (see paths.h).
  std::string socket;
  // A group whose members may use the socket too; root only.
  std::string group;
  // Connects at once, whatever the settings say.
  bool connect = false;
  // Logs every line of the core.
  bool verbose = false;
};

// Runs the daemon until SIGINT, SIGTERM or SIGHUP, then disconnects and
// returns the exit code.
int RunDaemon(const DaemonOptions& options);

}  // namespace defyx_cli
