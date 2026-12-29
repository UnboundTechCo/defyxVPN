#pragma once

#include <ostream>
#include <string>

#include "common/json.h"

namespace defyx_cli {

// Shows the daemon's reply to a request for people: the status, the methods,
// the settings or the account, as the request asked. A failed
// reply's error goes to err.
void PrintReply(const std::string& command, const Json& reply,
                std::ostream& out, std::ostream& err);

// How long ago a time was, like "2h 5m".
std::string Ago(long long seconds);

}  // namespace defyx_cli
