#include "core/dx_core.h"

#include <unistd.h>

#include "defyx_core.h"

namespace defyx_cli {
namespace {

constexpr const char* kLibrary = "libdxcore_amd64.so";

// The folder of the running program, with a trailing slash; empty when
// unknown.
std::string ProgramDir() {
  char path[4096];
  const ssize_t length = readlink("/proc/self/exe", path, sizeof(path) - 1);
  if (length <= 0) return {};
  const std::string program(path, static_cast<size_t>(length));
  return program.substr(0, program.find_last_of('/') + 1);
}

}  // namespace

std::vector<std::string> CoreLibraryCandidates() {
  std::vector<std::string> candidates;
  const std::string dir = ProgramDir();
  if (!dir.empty()) {
    candidates.push_back(dir + kLibrary);
    candidates.push_back(dir + "../lib/defyx/" + kLibrary);
  }
  for (const char* folder : {"/usr/local/lib/defyx/", "/usr/lib/defyx/",
                             "/opt/defyx/", "/usr/share/defyxvpn/lib/"}) {
    candidates.push_back(std::string(folder) + kLibrary);
  }
  return candidates;
}

std::string FindCoreLibrary(const std::string& path) {
  if (!path.empty()) return path;
  for (const std::string& candidate : CoreLibraryCandidates()) {
    if (access(candidate.c_str(), R_OK) == 0) return candidate;
  }
  return {};
}

bool DxCore::Load(const std::string& path) {
  return defyx_core::LoadCoreDll(FindCoreLibrary(path));
}

void DxCore::SetProgressHandler(
    std::function<void(const std::string&)> handler) {
  if (!handler) {
    defyx_core::RegisterProgressHandler(nullptr);
    return;
  }
  defyx_core::RegisterProgressHandler(
      [handler](std::string line) { handler(line); });
}

void DxCore::SetVerboseLogs(bool verbose) {
  defyx_core::EnableVerboseLogs(verbose);
}

void DxCore::SetCacheDir(const std::string& dir) {
  defyx_core::SetCacheDir(dir);
}

void DxCore::SetTimeZone(float hours) { defyx_core::SetTimeZone(hours); }

void DxCore::SetAsnName() { defyx_core::SetAsnName(); }

std::string DxCore::FetchFlowLine(const std::string& token) {
  const std::string flow_line = defyx_core::GetFlowLine(false, token);
  // The bridge says "default" when the core gave nothing.
  return flow_line == "default" ? std::string() : flow_line;
}

void DxCore::StartVPN(const std::string& cache_dir,
                      const std::string& flow_line,
                      const std::string& pattern, bool deep_scan) {
  defyx_core::StartVPN(cache_dir, flow_line, pattern, deep_scan);
}

void DxCore::StopVPN() { defyx_core::StopVPN(); }

bool DxCore::StartTunnel() {
  defyx_core::SetSplitTunnel("off", "", "");
  defyx_core::SetTunnelDNS(defyx_core::GetTunnelDNS());
  return defyx_core::StartTunnel();
}

void DxCore::StopTunnel() { defyx_core::StopTunnel(); }

bool DxCore::Move(const std::string& move) {
  return defyx_core::IsMove(move) && defyx_core::Move(move);
}

long long DxCore::MeasurePing() { return defyx_core::MeasurePing(); }

std::string DxCore::CountryCode() { return defyx_core::GetFlag(); }

std::string DxCore::Login(const std::string& email,
                          const std::string& password,
                          const std::string& device) {
  return defyx_core::Login(email, password, device);
}

std::string DxCore::LoginByCode(const std::string& code,
                                const std::string& device) {
  return defyx_core::LoginByCode(code, device);
}

}  // namespace defyx_cli
