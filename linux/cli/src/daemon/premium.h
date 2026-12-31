#pragma once

#include <string>

#include "common/json.h"
#include "core/core_port.h"
#include "engine/account.h"
#include "engine/engine.h"

namespace defyx_cli {

// Signing in to a Defyx Premium account through the core, as the app does:
// with an email and password, or with an access code. A sign-in fetches the
// FlowLine again, so the account's methods come at once.
class Premium {
 public:
  Premium(CorePort& core, AccountStore& account, Engine& engine);

  // Each answers {"ok": true, "account": ...} or {"ok": false, "error"}.
  Json SignIn(const std::string& email, const std::string& password);
  Json SignInByCode(const std::string& code);
  Json SignOut();

  // Whether someone is signed in, with which email, until when, and the
  // account's methods with their plans.
  Json Summary() const;
  // Whether someone is signed in and with which email; cheap enough to ask
  // with every status.
  Json Brief() const;

 private:
  Json Finish(const std::string& email, const std::string& answer);

  CorePort& core_;
  AccountStore& account_;
  Engine& engine_;
};

}  // namespace defyx_cli
