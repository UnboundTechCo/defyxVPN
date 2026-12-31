#pragma once

#include <string>

namespace defyx_cli {

// Asks on the terminal and reads the answer's line.
std::string Ask(const std::string& question);

// Asks on the terminal without showing what is typed, for a password or an
// access code.
std::string AskSecret(const std::string& question);

// The first line on standard input, for scripts that pipe a secret in.
std::string ReadStdinLine();

}  // namespace defyx_cli
