#pragma once

#include <windows.h>

#include <map>
#include <string>

// The user's moves through the core's steps and configs, by their channel
// method: nextStep, previousStep, nextConfig or previousConfig. Every export
// is optional: a DLL too old for a move can't start it.
class CoreMoves {
 public:
  static bool IsMove(const std::string& method);

  // Finds the moves' exports in library, forgetting any found before.
  void Load(HMODULE library);

  // Starts the move method names; true when the core started it.
  bool Move(const std::string& method) const;

 private:
  using Move_t = int (*)();
  std::map<std::string, Move_t> moves_;
};
