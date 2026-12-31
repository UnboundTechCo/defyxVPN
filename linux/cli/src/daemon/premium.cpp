#include "daemon/premium.h"

#include "common/log.h"
#include "daemon/messages.h"

namespace defyx_cli {

Premium::Premium(CorePort& core, AccountStore& account, Engine& engine)
    : core_(core), account_(account), engine_(engine) {}

Json Premium::SignIn(const std::string& email, const std::string& password) {
  if (email.empty() || password.empty()) {
    return Fail("an email and a password are needed");
  }
  return Finish(email, core_.Login(email, password, DeviceJson()));
}

Json Premium::SignInByCode(const std::string& code) {
  if (code.empty()) return Fail("an access code is needed");
  return Finish("", core_.LoginByCode(code, DeviceJson()));
}

Json Premium::Finish(const std::string& email, const std::string& answer) {
  const LoginResult result = ParseLoginAnswer(answer);
  if (!result.error.empty()) return Fail(result.error);
  if (!account_.Save(email, result.token)) {
    return Fail("could not save the sign-in");
  }
  Log("signed in to Defyx Premium");
  const bool fetched = engine_.RefreshFlowLine();
  Json reply = Summary();
  reply["methods_fetched"] = fetched;
  return reply;
}

Json Premium::SignOut() {
  if (!account_.Forget()) return Fail("no one is signed in");
  Log("signed out of Defyx Premium");
  engine_.DropAccountMethods();
  engine_.RefreshFlowLine();
  return Summary();
}

Json Premium::Summary() const {
  Json methods = Json::array();
  for (const Method& method : engine_.Methods()) {
    if (IsAccountSection(method.section)) methods.push_back(method.ToJson());
  }
  Json account = account_.Summary();
  account["methods"] = methods;
  return Ok({{"account", account}});
}

Json Premium::Brief() const { return account_.Summary(); }

}  // namespace defyx_cli
