#include "app/requests.h"

#include <cstdlib>
#include <functional>
#include <map>

#include "app/prompt.h"
#include "engine/settings.h"

namespace defyx_cli {
namespace {

using Builder = std::function<bool(const Args&, Json&, std::string&)>;

// Sets the request; true, for the builders to return.
bool Set(Json& request, Json value) {
  request = std::move(value);
  return true;
}

// "next" or "previous", by config (the default) or by method.
Builder MoveBuilder(const std::string& way) {
  return [way](const Args& args, Json& request, std::string& error) {
    const std::string by = args.Word(0).empty() ? "config" : args.Word(0);
    if (by != "config" && by != "method") {
      error = "say config or method";
      return false;
    }
    request = {{"cmd", "move"},
               {"move", way + (by == "method" ? "Step" : "Config")}};
    return true;
  };
}

bool MethodsRequest(const Args& args, Json& request, std::string& error) {
  const std::string action = args.Word(0).empty() ? "list" : args.Word(0);
  if (action == "list") return Set(request, {{"cmd", "methods"}});
  if (action == "reset" || action == "refresh") {
    request = {{"cmd", "methods." + action}};
    return true;
  }
  if (action == "enable" || action == "disable") {
    Json names(std::vector<std::string>(args.words.begin() + 1,
                                        args.words.end()));
    request = {{"cmd", "methods." + action}, {"names", names}};
    return true;
  }
  if (action == "move" && args.words.size() == 3) {
    const int place = std::atoi(args.Word(2).c_str());
    request = {{"cmd", "methods.move"}, {"name", args.Word(1)}, {"to", place}};
    return true;
  }
  error = "methods takes list, enable, disable, move NAME PLACE, reset or "
          "refresh";
  return false;
}

// Tun mode sends all of a server's traffic through Defyx, which can cut off
// the SSH session it was turned on from: that needs --yes.
bool SettingsRequest(const Args& args, Json& request, std::string& error) {
  const std::string action = args.Word(0).empty() ? "list" : args.Word(0);
  if (action == "list") return Set(request, {{"cmd", "settings"}});
  if (action != "set" || args.words.size() != 3) {
    error = "settings takes list, or set KEY VALUE";
    return false;
  }
  if (args.Word(1) == "mode" && args.Word(2) == kModeTunnel &&
      std::getenv("SSH_CONNECTION") && !args.Has("yes")) {
    error = "tun mode sends all of this machine's traffic through Defyx and "
            "can cut off this SSH session. Make sure you can reach the "
            "machine another way, then add --yes";
    return false;
  }
  request = {{"cmd", "settings.set"},
             {"key", args.Word(1)},
             {"value", args.Word(2)}};
  return true;
}

// The secret from standard input with --stdin, else asked for unseen.
std::string Secret(const Args& args, const std::string& question) {
  return args.Has("stdin") ? ReadStdinLine() : AskSecret(question);
}

bool LoginRequest(const Args& args, Json& request, std::string& error) {
  if (args.Has("code")) {
    request = {{"cmd", "login.code"}, {"code", Secret(args, "Access code: ")}};
  } else {
    std::string email = args.Word(0);
    if (email.empty()) email = Ask("Email: ");
    request = {{"cmd", "login"},
               {"email", email},
               {"password", Secret(args, "Password: ")}};
  }
  const bool complete = args.Has("code")
                            ? !request["code"].get<std::string>().empty()
                            : !request["email"].get<std::string>().empty() &&
                                  !request["password"].get<std::string>().empty();
  if (!complete) error = "nothing was entered";
  return complete;
}

// A command that is its own request, with no words.
Builder Simple(const std::string& command) {
  return [command](const Args&, Json& request, std::string&) {
    request = {{"cmd", command}};
    return true;
  };
}

}  // namespace

bool BuildRequest(const Args& args, Json& request, std::string& error) {
  static const std::map<std::string, Builder> kBuilders = {
      {"status", Simple("status")},     {"connect", Simple("connect")},
      {"disconnect", Simple("disconnect")}, {"ping", Simple("ping")},
      {"logout", Simple("logout")},     {"account", Simple("account")},
      {"next", MoveBuilder("next")},    {"previous", MoveBuilder("previous")},
      {"methods", MethodsRequest},      {"settings", SettingsRequest},
      {"login", LoginRequest},
  };
  const auto builder = kBuilders.find(args.command);
  if (builder == kBuilders.end()) {
    error = "unknown command: " + args.command + " (see defyx help)";
    return false;
  }
  return builder->second(args, request, error);
}

}  // namespace defyx_cli
