#include "core_moves.h"

namespace {
// Each move's channel method and the DLL export that starts it.
const std::map<std::string, const char*> kMoveExports = {
    {"nextStep", "WinNextStep"},
    {"previousStep", "WinPreviousStep"},
    {"nextConfig", "WinNextConfig"},
    {"previousConfig", "WinPreviousConfig"},
};
}  // namespace

bool CoreMoves::IsMove(const std::string& method) {
  return kMoveExports.count(method) > 0;
}

void CoreMoves::Load(HMODULE library) {
  moves_.clear();
  for (const auto& [method, name] : kMoveExports) {
    moves_[method] = reinterpret_cast<Move_t>(GetProcAddress(library, name));
  }
}

bool CoreMoves::Move(const std::string& method) const {
  auto found = moves_.find(method);
  return found != moves_.end() && found->second && found->second() != 0;
}
