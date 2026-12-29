#pragma once

#include <string>

namespace defyx_cli {

// Where a daemon keeps its files.
struct Paths {
  // Settings, the premium sign-in and the last FlowLine.
  std::string state_dir;
  // What the core learns of the network, kept between runs.
  std::string cache_dir;
  // The control socket the CLI talks through.
  std::string socket;
};

// A system service run by root: /var/lib/defyx, /var/cache/defyx and
// /run/defyx/defyx.sock.
Paths SystemPaths();

// A daemon of one user: $XDG_CONFIG_HOME/defyx, $XDG_CACHE_HOME/defyx-cli and
// $XDG_RUNTIME_DIR/defyx.sock, with the usual fallbacks.
Paths UserPaths();

// SystemPaths for root, else UserPaths.
Paths DaemonPaths();

// The socket a command talks to: $DEFYX_SOCKET, else the system service's
// when it runs, else the user's own.
std::string ClientSocket();

}  // namespace defyx_cli
