#include "common/paths.h"

#include <sys/stat.h>
#include <unistd.h>

#include <cstdlib>

namespace defyx_cli {
namespace {

std::string Env(const char* name) {
  const char* value = std::getenv(name);
  return value ? value : "";
}

// $name, or $HOME/fallback when it is unset.
std::string XdgDir(const char* name, const char* fallback) {
  const std::string value = Env(name);
  if (!value.empty()) return value;
  const std::string home = Env("HOME");
  return (home.empty() ? "/tmp" : home) + "/" + fallback;
}

bool Exists(const std::string& path) {
  struct stat info;
  return stat(path.c_str(), &info) == 0;
}

}  // namespace

Paths SystemPaths() {
  return {"/var/lib/defyx", "/var/cache/defyx", "/run/defyx/defyx.sock"};
}

Paths UserPaths() {
  std::string runtime = Env("XDG_RUNTIME_DIR");
  if (runtime.empty()) runtime = "/tmp/defyx-" + std::to_string(getuid());
  return {XdgDir("XDG_CONFIG_HOME", ".config") + "/defyx",
          XdgDir("XDG_CACHE_HOME", ".cache") + "/defyx-cli",
          runtime + "/defyx.sock"};
}

Paths DaemonPaths() { return geteuid() == 0 ? SystemPaths() : UserPaths(); }

std::string ClientSocket() {
  const std::string chosen = Env("DEFYX_SOCKET");
  if (!chosen.empty()) return chosen;
  const std::string system = SystemPaths().socket;
  if (geteuid() == 0 || Exists(system)) return system;
  return UserPaths().socket;
}

}  // namespace defyx_cli
