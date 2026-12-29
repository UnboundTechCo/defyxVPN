#pragma once

#include <string>

#include "app/args.h"
#include "common/json.h"

namespace defyx_cli {

// The daemon request for a command line ("defyx methods enable X" gives
// {"cmd": "methods.enable", "names": ["X"]}). Asks for what a sign-in needs.
// False, with the reason in error, for a command line that makes no sense.
bool BuildRequest(const Args& args, Json& request, std::string& error);

}  // namespace defyx_cli
