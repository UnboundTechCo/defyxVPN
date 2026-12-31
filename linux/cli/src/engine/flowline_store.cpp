#include "engine/flowline_store.h"

#include "common/files.h"
#include "engine/methods.h"

namespace defyx_cli {

FlowLineStore::FlowLineStore(std::string path) : path_(std::move(path)) {
  const Json saved = ReadJsonFile(path_);
  const auto methods = saved.find("methods");
  methods_ = methods != saved.end() && methods->is_array() ? *methods
                                                           : Json::array();
  fetched_at_ = saved.value("fetched_at", 0LL);
}

bool FlowLineStore::Keep(const std::string& flow_line, long long now) {
  const Json decoded = Json::parse(flow_line, nullptr, false);
  if (!decoded.is_object()) return false;
  const auto methods = decoded.find("flowLine");
  // A payload without methods must never replace a good list.
  if (methods == decoded.end() || !methods->is_array() || methods->empty()) {
    return false;
  }
  std::lock_guard<std::mutex> lock(mutex_);
  methods_ = *methods;
  fetched_at_ = now;
  Save();
  return true;
}

Json FlowLineStore::Methods() const {
  std::lock_guard<std::mutex> lock(mutex_);
  return methods_;
}

long long FlowLineStore::FetchedAt() const {
  std::lock_guard<std::mutex> lock(mutex_);
  return fetched_at_;
}

void FlowLineStore::DropAccountMethods() {
  std::lock_guard<std::mutex> lock(mutex_);
  methods_ = WithoutAccountMethods(methods_);
  Save();
}

void FlowLineStore::Save() {
  WriteJsonFile(path_, {{"methods", methods_}, {"fetched_at", fetched_at_}});
}

}  // namespace defyx_cli
