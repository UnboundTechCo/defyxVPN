#include "app/args.h"

#include <set>

namespace defyx_cli {
namespace {

const std::set<std::string> kValueOptions = {"socket", "core", "group",
                                             "timeout"};

}  // namespace

bool Args::Has(const std::string& option) const {
  return options.count(option) > 0;
}

std::string Args::Value(const std::string& option) const {
  const auto found = options.find(option);
  return found == options.end() ? std::string() : found->second;
}

std::string Args::Word(size_t index) const {
  return index < words.size() ? words[index] : std::string();
}

bool ParseArgs(int argc, const char* const* argv, Args& args,
               std::string& error) {
  args = Args();
  bool only_words = false;
  for (int i = 1; i < argc; ++i) {
    const std::string arg = argv[i];
    if (only_words || arg.size() < 3 || arg.compare(0, 2, "--") != 0) {
      if (arg == "--") {
        only_words = true;
      } else if (arg == "-h") {
        args.options["help"] = "";
      } else if (args.command.empty()) {
        args.command = arg;
      } else {
        args.words.push_back(arg);
      }
      continue;
    }
    std::string name = arg.substr(2);
    std::string value;
    const size_t equals = name.find('=');
    if (equals != std::string::npos) {
      value = name.substr(equals + 1);
      name = name.substr(0, equals);
    } else if (kValueOptions.count(name)) {
      if (i + 1 >= argc) {
        error = "--" + name + " needs a value";
        return false;
      }
      value = argv[++i];
    }
    args.options[name] = value;
  }
  return true;
}

}  // namespace defyx_cli
