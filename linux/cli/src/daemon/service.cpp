#include "daemon/service.h"

#include <map>
#include <set>

#ifndef DEFYX_CLI_VERSION
#define DEFYX_CLI_VERSION "dev"
#endif

namespace defyx_cli {
namespace {

const std::set<std::string> kMoves = {"nextStep", "previousStep", "nextConfig",
                                      "previousConfig"};

}  // namespace

Service::Service(Engine& engine, SettingsStore& settings, Premium& premium)
    : engine_(engine), settings_(settings), premium_(premium) {}

Service::Command Service::Find(const std::string& name) {
  static const std::map<std::string, Command> kCommands = {
      {"status", &Service::Status},
      {"connect", &Service::Connect},
      {"disconnect", &Service::Disconnect},
      {"move", &Service::Move},
      {"ping", &Service::Ping},
      {"settings", &Service::GetSettings},
      {"settings.set", &Service::ChangeSetting},
      {"methods", &Service::Methods},
      {"methods.enable", &Service::EnableMethods},
      {"methods.disable", &Service::DisableMethods},
      {"methods.move", &Service::MoveMethod},
      {"methods.reset", &Service::ResetMethods},
      {"methods.refresh", &Service::RefreshMethods},
      {"login", &Service::SignIn},
      {"login.code", &Service::SignInByCode},
      {"logout", &Service::SignOut},
      {"account", &Service::Account},
      {"version", &Service::Version},
  };
  const auto found = kCommands.find(name);
  return found == kCommands.end() ? nullptr : found->second;
}

Json Service::Handle(const Json& request) {
  if (!request.is_object()) return Fail("a request is a JSON object");
  const std::string name = TextOf(request, "cmd");
  const Command command = Find(name);
  if (!command) return Fail("unknown command: " + name);
  try {
    return (this->*command)(request);
  } catch (const std::exception& error) {
    return Fail(std::string("the command failed: ") + error.what());
  }
}

Json Service::Status(const Json&) {
  return Ok({{"status", engine_.GetStatus().ToJson()},
             {"account", premium_.Brief()}});
}

Json Service::Connect(const Json& request) {
  const std::string error = engine_.Connect();
  return error.empty() ? Status(request) : Fail(error);
}

Json Service::Disconnect(const Json& request) {
  engine_.Disconnect();
  return Status(request);
}

Json Service::Move(const Json& request) {
  const std::string move = TextOf(request, "move");
  if (!kMoves.count(move)) return Fail("unknown move: " + move);
  if (!engine_.Move(move)) {
    return Fail("there is no connection to move, or the core can't move now");
  }
  return Status(request);
}

Json Service::Ping(const Json&) {
  const defyx_cli::Status status = engine_.Measure();
  if (status.state != State::kConnected) return Fail("not connected");
  return Ok({{"status", status.ToJson()}});
}

Json Service::GetSettings(const Json&) {
  Json settings = settings_.Get().ToJson();
  settings.erase("methods");
  return Ok({{"settings", settings}});
}

Json Service::ChangeSetting(const Json& request) {
  const std::string key = TextOf(request, "key");
  std::string error;
  const bool saved = settings_.Update([&](Settings& settings) {
    error = SetSetting(settings, key, TextOf(request, "value"));
  });
  if (!error.empty()) return Fail(error);
  if (!saved) return Fail("could not save the settings");
  Json reply = GetSettings(request);
  if (engine_.GetStatus().Active() && (key == "mode" || key == "deep-scan" ||
                                       key == "reports")) {
    reply["note"] = "this applies from the next connect";
  }
  return reply;
}

Json Service::Version(const Json&) {
  return Ok({{"version", DEFYX_CLI_VERSION}});
}

}  // namespace defyx_cli
