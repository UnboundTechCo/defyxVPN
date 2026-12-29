#pragma once

#include <string>

#include "common/json.h"
#include "daemon/premium.h"
#include "daemon/messages.h"
#include "engine/engine.h"
#include "engine/settings.h"

namespace defyx_cli {

// The daemon's commands: one JSON request ({"cmd": "connect", ...}) in, one
// JSON reply ({"ok": true, ...} or {"ok": false, "error": ...}) out. The CLI
// talks to it through the control socket.
class Service {
 public:
  Service(Engine& engine, SettingsStore& settings, Premium& premium);

  // Answers one request; never throws.
  Json Handle(const Json& request);

 private:
  using Command = Json (Service::*)(const Json&);
  static Command Find(const std::string& name);

  Json Status(const Json& request);
  Json Connect(const Json& request);
  Json Disconnect(const Json& request);
  Json Move(const Json& request);
  Json Ping(const Json& request);
  Json GetSettings(const Json& request);
  Json ChangeSetting(const Json& request);
  Json Version(const Json& request);

  // service_methods.cpp
  Json Methods(const Json& request);
  Json EnableMethods(const Json& request);
  Json DisableMethods(const Json& request);
  Json SwitchMethods(const Json& request, bool on);
  Json MoveMethod(const Json& request);
  Json ResetMethods(const Json& request);
  Json RefreshMethods(const Json& request);
  Json SignIn(const Json& request);
  Json SignInByCode(const Json& request);
  Json SignOut(const Json& request);
  Json Account(const Json& request);

  Engine& engine_;
  SettingsStore& settings_;
  Premium& premium_;
};

}  // namespace defyx_cli
