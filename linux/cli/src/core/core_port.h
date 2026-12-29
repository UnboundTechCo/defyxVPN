#pragma once

#include <functional>
#include <string>

namespace defyx_cli {

// The core's proxy, which every method connects through.
constexpr const char* kProxyAddress = "127.0.0.1:5000";

// What the CLI asks of the Defyx core. The daemon uses the core library
// (DxCore); the tests use a fake.
class CorePort {
 public:
  virtual ~CorePort() = default;

  // Receives each progress line of the core, on the core's own threads, while
  // the core holds its locks: the handler must not call the core.
  virtual void SetProgressHandler(
      std::function<void(const std::string&)> handler) = 0;
  virtual void SetVerboseLogs(bool verbose) = 0;
  virtual void SetCacheDir(const std::string& dir) = 0;
  virtual void SetTimeZone(float hours) = 0;
  // Looks up the network's provider, which the core picks methods by.
  virtual void SetAsnName() = 0;

  // The FlowLine as JSON, with the methods of the account the token signs in;
  // empty when none could be had.
  virtual std::string FetchFlowLine(const std::string& token) = 0;

  virtual void StartVPN(const std::string& cache_dir,
                        const std::string& flow_line,
                        const std::string& pattern, bool deep_scan) = 0;
  virtual void StopVPN() = 0;

  // Sends all of the device's traffic to the core's proxy; needs root. True
  // when the tunnel is up.
  virtual bool StartTunnel() = 0;
  virtual void StopTunnel() = 0;

  // Starts a move: "nextStep", "previousStep", "nextConfig" or
  // "previousConfig". True when the core started it.
  virtual bool Move(const std::string& move) = 0;

  // The connection's ping in milliseconds; 0 or less when it failed.
  virtual long long MeasurePing() = 0;
  // The two-letter country the connection comes out in; "xx" when unknown.
  virtual std::string CountryCode() = 0;

  // The core's answer to a premium sign-in (see ParseLoginAnswer).
  virtual std::string Login(const std::string& email,
                            const std::string& password,
                            const std::string& device) = 0;
  virtual std::string LoginByCode(const std::string& code,
                                  const std::string& device) = 0;
};

}  // namespace defyx_cli
