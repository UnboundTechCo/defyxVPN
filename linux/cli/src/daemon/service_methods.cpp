// The service's commands for connection methods and the premium sign-in.
#include "daemon/service.h"

namespace defyx_cli {
namespace {

// The request's "names", as strings.
std::vector<std::string> Names(const Json& request) {
  std::vector<std::string> names;
  const auto value = request.find("names");
  if (value == request.end() || !value->is_array()) return names;
  for (const Json& name : *value) {
    if (name.is_string()) names.push_back(name.get<std::string>());
  }
  return names;
}

}  // namespace

Json Service::Methods(const Json&) {
  Json methods = Json::array();
  for (const Method& method : engine_.Methods()) {
    methods.push_back(method.ToJson());
  }
  return Ok({{"methods", methods}});
}

Json Service::EnableMethods(const Json& request) {
  return SwitchMethods(request, true);
}

Json Service::DisableMethods(const Json& request) {
  return SwitchMethods(request, false);
}

Json Service::SwitchMethods(const Json& request, bool on) {
  const std::vector<std::string> names = Names(request);
  if (names.empty()) return Fail("name at least one method");
  const std::string error =
      engine_.ChangeMethods([&](std::vector<Method>& methods) {
        for (const std::string& name : names) {
          const int index = FindMethod(methods, name);
          if (index < 0) return "no method is called " + name;
          methods[static_cast<size_t>(index)].enabled = on;
        }
        return std::string();
      });
  return error.empty() ? Methods(request) : Fail(error);
}

Json Service::MoveMethod(const Json& request) {
  const std::string name = TextOf(request, "name");
  const auto to = request.find("to");
  if (to == request.end() || !to->is_number_integer()) {
    return Fail("say which place to move it to, counting from 1");
  }
  const long place = to->get<long>();
  const std::string error =
      engine_.ChangeMethods([&](std::vector<Method>& methods) {
        const int index = FindMethod(methods, name);
        if (index < 0) return "no method is called " + name;
        const Method method = methods[static_cast<size_t>(index)];
        methods.erase(methods.begin() + index);
        const long last = static_cast<long>(methods.size());
        const long at = place < 1 ? 0 : (place > last ? last : place - 1);
        methods.insert(methods.begin() + at, method);
        return std::string();
      });
  return error.empty() ? Methods(request) : Fail(error);
}

Json Service::ResetMethods(const Json& request) {
  engine_.ResetMethods();
  return Methods(request);
}

Json Service::RefreshMethods(const Json& request) {
  if (!engine_.RefreshFlowLine()) {
    return Fail("could not fetch the FlowLine; the methods stay as they were");
  }
  return Methods(request);
}

Json Service::SignIn(const Json& request) {
  return premium_.SignIn(TextOf(request, "email"), TextOf(request, "password"));
}

Json Service::SignInByCode(const Json& request) {
  return premium_.SignInByCode(TextOf(request, "code"));
}

Json Service::SignOut(const Json&) { return premium_.SignOut(); }

Json Service::Account(const Json&) { return premium_.Summary(); }

}  // namespace defyx_cli
