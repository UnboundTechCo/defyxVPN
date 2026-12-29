#pragma once

#include <string>

#include "common/json.h"

namespace defyx_cli {

// A reply that went well: fields with "ok": true.
inline Json Ok(Json fields = Json::object()) {
  fields["ok"] = true;
  return fields;
}

// A reply that failed, with the reason to show.
inline Json Fail(const std::string& error) {
  return {{"ok", false}, {"error", error}};
}

}  // namespace defyx_cli
