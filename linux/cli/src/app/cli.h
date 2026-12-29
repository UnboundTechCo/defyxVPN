#pragma once

namespace defyx_cli {

// Runs the defyx command line and returns its exit code: 0 done, 1 refused
// or failed, 2 wrong usage, 3 no daemon answered.
int RunCli(int argc, const char* const* argv);

}  // namespace defyx_cli
