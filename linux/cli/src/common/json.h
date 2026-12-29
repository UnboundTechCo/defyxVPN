#pragma once

#include <string>

#include <nlohmann/json.hpp>

namespace defyx_cli {

using Json = nlohmann::json;

// The JSON on one line. Text that isn't valid UTF-8 is replaced, never thrown
// on: labels and errors come from the core and servers.
inline std::string JsonLine(const Json& value) {
  return value.dump(-1, ' ', false, Json::error_handler_t::replace);
}

// The object's text field key; empty when it has none.
inline std::string TextOf(const Json& json, const char* key) {
  const auto value = json.find(key);
  return value != json.end() && value->is_string() ? value->get<std::string>()
                                                   : std::string();
}

// The object's number field key; 0 when it has none.
inline long long NumberOf(const Json& json, const char* key) {
  const auto value = json.find(key);
  return value != json.end() && value->is_number() ? value->get<long long>()
                                                   : 0;
}

}  // namespace defyx_cli
