#pragma once

#include <ctime>
#include <string>
#include <vector>

#include "common/json.h"

namespace defyx_cli {

// One connection method of the FlowLine, as the user has it.
struct Method {
  std::string label;
  std::string description;
  // "builtin", "premium", "market" or "rewards", as the app sorts them.
  std::string section;
  // The premium plan it belongs to, and when it runs out (ISO 8601).
  std::string plan;
  std::string expires;
  bool enabled = false;

  bool ExpiredAt(std::time_t now) const;
  Json ToJson() const;
};

// The user's choice for one method: on or off, in the user's order.
struct MethodChoice {
  std::string label;
  bool enabled = false;
};

// The methods of the FlowLine's method list, in its order, each switched on
// as the FlowLine says.
std::vector<Method> MethodsOf(const Json& flow_methods);

// The methods in the user's order and with the user's switches. Methods the
// user never saw keep the FlowLine's switch and are put where the FlowLine
// has them; choices for methods that are gone are dropped.
std::vector<Method> Arrange(const std::vector<Method>& methods,
                            const std::vector<MethodChoice>& choices);

std::vector<MethodChoice> ChoicesOf(const std::vector<Method>& methods);

// What the core is asked to try: the labels of the methods that are on and
// not run out, in order, comma separated.
std::string PatternOf(const std::vector<Method>& methods, std::time_t now);

// The method list as the core takes it, with the user's consent to share
// connection reports (the app's withReportConsent).
std::string CoreFlowLine(const Json& flow_methods, bool reports);

// Whether the section belongs to an account: premium, market or rewards.
bool IsAccountSection(const std::string& section);

// The FlowLine's method list without the methods of an account, for when no
// one is signed in.
Json WithoutAccountMethods(const Json& flow_methods);

// The index of the method named by label (any case) or by its number from 1;
// -1 when none is.
int FindMethod(const std::vector<Method>& methods, const std::string& name);

}  // namespace defyx_cli
