#include "core_notes.h"

#include <dlfcn.h>

#include <atomic>
#include <string>

#include "defyx_core.h"

namespace defyx_core {
namespace {
typedef void (*dx_network_changed_fn)(const char*);
typedef int (*dx_rate_connection_fn)(int);
typedef char* (*dx_data_use_fn)();
typedef void (*dx_free_string_fn)(char*);
std::atomic<dx_network_changed_fn> g_network_changed{nullptr};
std::atomic<dx_rate_connection_fn> g_rate_connection{nullptr};
std::atomic<dx_data_use_fn> g_data_use{nullptr};
std::atomic<dx_free_string_fn> g_free_string{nullptr};

template <typename Fn>
void Load(void* library, const char* name, std::atomic<Fn>& export_fn) {
  void* found = library ? dlsym(library, name) : nullptr;
  if (library && !found) LogMessage(std::string("Missing export: ") + name);
  export_fn = reinterpret_cast<Fn>(found);
}
}  // namespace

void LoadNotes(void* library) {
  Load(library, "NetworkChanged", g_network_changed);
  Load(library, "RateConnection", g_rate_connection);
  Load(library, "DataUse", g_data_use);
  Load(library, "FreeString", g_free_string);
}

void NetworkChanged(const std::string& link) {
  LogMessage("NetworkChanged called link=" + link);
  if (auto tell = g_network_changed.load()) tell(link.c_str());
}

bool RateConnection(bool good) {
  LogMessage(std::string("RateConnection called good=") + (good ? "true" : "false"));
  auto rate = g_rate_connection.load();
  return rate && rate(good ? 1 : 0) != 0;
}

std::string GetDataUse() {
  auto count = g_data_use.load();
  char* counted = count ? count() : nullptr;
  if (!counted) return {};
  std::string answer(counted);
  if (auto free_string = g_free_string.load()) free_string(counted);
  return answer;
}
}  // namespace defyx_core
