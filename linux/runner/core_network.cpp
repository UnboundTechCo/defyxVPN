#include "core_network.h"

#include <dlfcn.h>

#include <atomic>
#include <string>

#include "defyx_core.h"

namespace defyx_core {
namespace {
typedef void (*dx_network_changed_fn)(const char*);
std::atomic<dx_network_changed_fn> g_network_changed{nullptr};
}  // namespace

void LoadNetwork(void* library) {
  void* found = library ? dlsym(library, "NetworkChanged") : nullptr;
  if (library && !found) LogMessage("Missing export: NetworkChanged");
  g_network_changed = reinterpret_cast<dx_network_changed_fn>(found);
}

void NetworkChanged(const std::string& link) {
  LogMessage("NetworkChanged called link=" + link);
  if (auto tell = g_network_changed.load()) tell(link.c_str());
}
}  // namespace defyx_core
