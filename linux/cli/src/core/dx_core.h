#pragma once

#include <string>
#include <vector>

#include "core/core_port.h"

namespace defyx_cli {

// The places the core library is looked for when no path is given: next to
// the CLI, then where the Defyx packages install it.
std::vector<std::string> CoreLibraryCandidates();

// path when given, else the first candidate that exists; empty when none
// does (the system's library path is tried then).
std::string FindCoreLibrary(const std::string& path);

// The Defyx core library (libdxcore_amd64.so), through the Linux app's own
// bridge in linux/runner/defyx_core.cpp.
class DxCore : public CorePort {
 public:
  // Loads the library from path, or the usual places when it is empty. False
  // when it can't be loaded.
  static bool Load(const std::string& path);

  void SetProgressHandler(
      std::function<void(const std::string&)> handler) override;
  void SetVerboseLogs(bool verbose) override;
  void SetCacheDir(const std::string& dir) override;
  void SetTimeZone(float hours) override;
  void SetAsnName() override;
  std::string FetchFlowLine(const std::string& token) override;
  void StartVPN(const std::string& cache_dir, const std::string& flow_line,
                const std::string& pattern, bool deep_scan) override;
  void StopVPN() override;
  bool StartTunnel() override;
  void StopTunnel() override;
  bool Move(const std::string& move) override;
  long long MeasurePing() override;
  std::string CountryCode() override;
  std::string Login(const std::string& email, const std::string& password,
                    const std::string& device) override;
  std::string LoginByCode(const std::string& code,
                          const std::string& device) override;
};

}  // namespace defyx_cli
