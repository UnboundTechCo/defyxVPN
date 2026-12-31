#pragma once

#include <string>

#include "common/json.h"

namespace defyx_cli {

// The file's text; empty when it can't be read.
std::string ReadFile(const std::string& path);

// Writes text through a temporary file and a rename, so a crash never leaves
// half a file. Only the owner can read the file. True when written.
bool WriteFileAtomic(const std::string& path, const std::string& text);

// The JSON object in the file; an empty object when it is missing or broken.
Json ReadJsonFile(const std::string& path);

bool WriteJsonFile(const std::string& path, const Json& value);

// Creates the folder and its parents, each only its owner can open. True when
// it exists afterwards.
bool EnsureDir(const std::string& path);

// A random token of 32 bytes, hex encoded; empty when the system has no
// randomness to give.
std::string RandomToken();

}  // namespace defyx_cli
