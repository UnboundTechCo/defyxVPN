#pragma once

#include <string>

#include "common/json.h"

namespace defyx_cli {

enum class State { kDisconnected, kConnecting, kConnected, kDisconnecting,
                   kFailed };

const char* StateName(State state);

// Where the connection is, as `defyx status` shows it.
struct Status {
  State state = State::kDisconnected;
  // "proxy" or "tun", as the connection was made.
  std::string mode;
  // The method the core tries or connected with, and its place.
  std::string method;
  int step = 0;
  int steps = 0;
  // When it connected, in seconds since 1970; 0 while not connected.
  long long since = 0;
  // Where the connection comes out, and its ping in milliseconds; empty and
  // 0 until measured.
  std::string country;
  long long ping = 0;
  // Why the last attempt failed or ended.
  std::string error;

  bool Active() const {
    return state == State::kConnecting || state == State::kConnected;
  }

  Json ToJson() const;
};

}  // namespace defyx_cli
