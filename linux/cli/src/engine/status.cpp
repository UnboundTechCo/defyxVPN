#include "engine/status.h"

#include "core/core_port.h"

namespace defyx_cli {

const char* StateName(State state) {
  switch (state) {
    case State::kConnecting:
      return "connecting";
    case State::kConnected:
      return "connected";
    case State::kDisconnecting:
      return "disconnecting";
    case State::kFailed:
      return "failed";
    case State::kDisconnected:
      break;
  }
  return "disconnected";
}

Json Status::ToJson() const {
  return {{"state", StateName(state)},
          {"mode", mode},
          {"proxy", std::string("socks5://") + kProxyAddress},
          {"method", method},
          {"step", step},
          {"steps", steps},
          {"since", since},
          {"country", country},
          {"ping", ping},
          {"error", error}};
}

}  // namespace defyx_cli
