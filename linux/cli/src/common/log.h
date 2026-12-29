#pragma once

#include <string>

namespace defyx_cli {

// Writes one line to the daemon's log (stderr, which systemd keeps). Never
// pass tokens, passwords, addresses or configs.
void Log(const std::string& message);

// Writes the log to fd from now on, so that stderr itself can be silenced.
void SetLogFd(int fd);

// Stops or resumes logging, for the tests.
void SetLogQuiet(bool quiet);

}  // namespace defyx_cli
