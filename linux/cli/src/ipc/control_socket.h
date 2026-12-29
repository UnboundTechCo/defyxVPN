#pragma once

#include <string>

#include "common/json.h"
#include "daemon/service.h"
#include "ipc/listener.h"

namespace defyx_cli {

// The daemon's control socket: a Unix socket where each connection sends one
// JSON request on a line and reads one JSON reply on a line.
class ControlServer {
 public:
  explicit ControlServer(Service& service);
  ~ControlServer();

  // Listens at path. Only the daemon's user can use the socket, and the
  // members of group when one is named. An error, or empty.
  std::string Listen(const std::string& path, const std::string& group);
  void Stop();

 private:
  void Serve(int client);

  Service& service_;
  Listener listener_;
  std::string path_;
};

// Sends one request to the daemon at path. False, with the reason in error,
// when no daemon answered.
bool SendRequest(const std::string& path, const Json& request, Json& reply,
                 std::string& error);

}  // namespace defyx_cli
