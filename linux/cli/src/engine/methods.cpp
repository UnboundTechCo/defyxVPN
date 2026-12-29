#include "engine/methods.h"

#include <algorithm>
#include <cctype>
#include <cstdio>
#include <set>

namespace defyx_cli {
namespace {

std::string Text(const Json& flow, const char* key) {
  const auto value = flow.find(key);
  if (value == flow.end()) return {};
  if (value->is_string()) return value->get<std::string>();
  if (value->is_number()) return value->dump();
  return {};
}

bool Flag(const Json& flow, const char* key) {
  const auto value = flow.find(key);
  return value != flow.end() && value->is_boolean() && value->get<bool>();
}

// The app's sections (MethodSectionOf): by kind, or by the older flags.
std::string SectionOf(const Json& flow) {
  const std::string kind = Text(flow, "kind");
  if (kind == "premium" || kind == "market" || kind == "builtin") return kind;
  if (!kind.empty()) return "rewards";
  if (Flag(flow, "isPremium")) return "premium";
  if (Flag(flow, "isMarket")) return "market";
  return "builtin";
}

std::string Lower(std::string text) {
  std::transform(text.begin(), text.end(), text.begin(),
                 [](unsigned char c) { return std::tolower(c); });
  return text;
}

// Seconds since 1970 of a time like "2026-12-31T23:59:59Z", read as UTC; -1
// when it can't be read.
std::time_t ParseTime(const std::string& text) {
  std::tm time{};
  const int read = std::sscanf(text.c_str(), "%d-%d-%d%*c%d:%d:%d",
                               &time.tm_year, &time.tm_mon, &time.tm_mday,
                               &time.tm_hour, &time.tm_min, &time.tm_sec);
  if (read < 3) return -1;
  time.tm_year -= 1900;
  time.tm_mon -= 1;
  return timegm(&time);
}

}  // namespace

bool Method::ExpiredAt(std::time_t now) const {
  const std::time_t end = expires.empty() ? -1 : ParseTime(expires);
  return end >= 0 && end <= now;
}

Json Method::ToJson() const {
  Json json = {{"label", label},
               {"description", description},
               {"section", section},
               {"enabled", enabled}};
  if (!plan.empty()) json["plan"] = plan;
  if (!expires.empty()) json["expires"] = expires;
  return json;
}

std::vector<Method> MethodsOf(const Json& flow_methods) {
  std::vector<Method> methods;
  if (!flow_methods.is_array()) return methods;
  for (const Json& flow : flow_methods) {
    if (!flow.is_object() || Text(flow, "label").empty()) continue;
    std::string expires = Text(flow, "expireAt");
    if (expires.empty()) expires = Text(flow, "expire_at");
    methods.push_back({Text(flow, "label"), Text(flow, "description"),
                       SectionOf(flow), Text(flow, "planName"), expires,
                       Flag(flow, "enabled")});
  }
  return methods;
}

std::vector<Method> Arrange(const std::vector<Method>& methods,
                            const std::vector<MethodChoice>& choices) {
  std::vector<Method> arranged;
  std::set<std::string> placed;
  for (const MethodChoice& choice : choices) {
    const auto found =
        std::find_if(methods.begin(), methods.end(), [&](const Method& m) {
          return m.label == choice.label;
        });
    if (found == methods.end() || !placed.insert(choice.label).second) {
      continue;
    }
    arranged.push_back(*found);
    arranged.back().enabled = choice.enabled;
  }
  for (size_t i = 0; i < methods.size(); ++i) {
    if (!placed.insert(methods[i].label).second) continue;
    const size_t at = std::min(i, arranged.size());
    arranged.insert(arranged.begin() + static_cast<long>(at), methods[i]);
  }
  return arranged;
}

std::vector<MethodChoice> ChoicesOf(const std::vector<Method>& methods) {
  std::vector<MethodChoice> choices;
  for (const Method& method : methods) {
    choices.push_back({method.label, method.enabled});
  }
  return choices;
}

std::string PatternOf(const std::vector<Method>& methods, std::time_t now) {
  std::string pattern;
  for (const Method& method : methods) {
    if (!method.enabled || method.ExpiredAt(now)) continue;
    if (!pattern.empty()) pattern += ",";
    pattern += method.label;
  }
  return pattern;
}

std::string CoreFlowLine(const Json& flow_methods, bool reports) {
  return Json{{"methods", flow_methods}, {"reports", reports}}.dump();
}

bool IsAccountSection(const std::string& section) {
  return section != "builtin";
}

Json WithoutAccountMethods(const Json& flow_methods) {
  Json kept = Json::array();
  if (!flow_methods.is_array()) return kept;
  for (const Json& flow : flow_methods) {
    if (!flow.is_object() || !IsAccountSection(SectionOf(flow))) {
      kept.push_back(flow);
    }
  }
  return kept;
}

int FindMethod(const std::vector<Method>& methods, const std::string& name) {
  const bool number = !name.empty() &&
                      std::all_of(name.begin(), name.end(), ::isdigit);
  if (number) {
    const long index = std::strtol(name.c_str(), nullptr, 10) - 1;
    if (index >= 0 && index < static_cast<long>(methods.size())) {
      return static_cast<int>(index);
    }
  }
  for (size_t i = 0; i < methods.size(); ++i) {
    if (Lower(methods[i].label) == Lower(name)) return static_cast<int>(i);
  }
  return -1;
}

}  // namespace defyx_cli
