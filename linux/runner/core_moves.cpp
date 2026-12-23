#include "core_moves.h"

#include <dlfcn.h>

#include <map>
#include <mutex>
#include <string>

#include "defyx_core.h"

namespace defyx_core {
namespace {
typedef int (*dx_move_fn)();

// Each move's channel method and the library export that starts it.
const std::map<std::string, std::string> kMoveExports = {
    {"nextStep", "NextStep"},
    {"previousStep", "PreviousStep"},
    {"nextConfig", "NextConfig"},
    {"previousConfig", "PreviousConfig"},
};

std::mutex g_moves_mutex;
std::map<std::string, dx_move_fn> g_moves;

dx_move_fn Find(const std::string& method) {
  std::lock_guard<std::mutex> lock(g_moves_mutex);
  auto found = g_moves.find(method);
  return found == g_moves.end() ? nullptr : found->second;
}
}  // namespace

void LoadMoves(void* library) {
  std::lock_guard<std::mutex> lock(g_moves_mutex);
  g_moves.clear();
  if (!library) return;
  for (const auto& [method, name] : kMoveExports) {
    auto move = reinterpret_cast<dx_move_fn>(dlsym(library, name.c_str()));
    if (!move) LogMessage("Missing export: " + name);
    g_moves[method] = move;
  }
}

bool IsMove(const std::string& method) {
  return kMoveExports.count(method) > 0;
}

bool Move(const std::string& method) {
  try {
    LogMessage(method + " called");
    LoadCoreDll("");
    if (auto move = Find(method)) {
      const bool started = move() != 0;
      LogMessage(method + " returned " + (started ? "true" : "false"));
      return started;
    }
  } catch (...) {}
  return false;
}
}  // namespace defyx_core
