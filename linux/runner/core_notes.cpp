#include "core_notes.h"

#include <dlfcn.h>

#include <atomic>
#include <string>

#include "defyx_core.h"

namespace defyx_core {
namespace {
typedef void (*dx_network_changed_fn)(const char*);
typedef int (*dx_rate_connection_fn)(int);
std::atomic<dx_network_changed_fn> g_network_changed{nullptr};
std::atomic<dx_rate_connection_fn> g_rate_connection{nullptr};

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
}  // namespace defyx_core
