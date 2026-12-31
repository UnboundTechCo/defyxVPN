#pragma once

#include <map>
#include <string>
#include <vector>

namespace defyx_cli {

// A command line: the command, its words, and its --options.
struct Args {
  std::string command;
  std::vector<std::string> words;
  std::map<std::string, std::string> options;

  bool Has(const std::string& option) const;
  // The option's value; empty when it was not given.
  std::string Value(const std::string& option) const;
  // The word at index; empty when there are fewer.
  std::string Word(size_t index) const;
};

// Reads argv. Options that take a value (--socket PATH or --socket=PATH) are
// known by name; the rest are switches. False, with the reason in error, for
// an option that lacks its value.
bool ParseArgs(int argc, const char* const* argv, Args& args,
               std::string& error);

}  // namespace defyx_cli
