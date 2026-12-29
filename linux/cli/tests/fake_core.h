#pragma once

#include <functional>
#include <mutex>
#include <string>
#include <vector>

#include "core/core_port.h"

namespace defyx_test {

// A core that records what it is asked and answers as the test sets it.
class FakeCore : public defyx_cli::CorePort {
 public:
  // The FlowLine it gives, and what sign-ins answer.
  std::string flow_line;
  std::string login_answer;
  bool tunnel_starts = true;
  bool move_starts = true;
  // Runs inside FetchFlowLine, to hold a connect up.
  std::function<void()> on_fetch;

  // Every call, in order: "StartVPN", "StopTunnel", ...
  std::vector<std::string> Calls() {
    std::lock_guard<std::mutex> lock(mutex_);
    return calls_;
  }
  bool Called(const std::string& name) {
    for (const std::string& call : Calls()) {
      if (call == name) return true;
    }
    return false;
  }
  std::string pattern, started_flow_line, token, device;
  bool deep_scan = false;

  // Sends a progress line as the core would.
  void Say(const std::string& line) {
    if (handler_) handler_(line);
  }

  void SetProgressHandler(
      std::function<void(const std::string&)> handler) override {
    handler_ = std::move(handler);
  }
  void SetVerboseLogs(bool) override {}
  void SetCacheDir(const std::string&) override { Note("SetCacheDir"); }
  void SetTimeZone(float) override {}
  void SetAsnName() override {}
  std::string FetchFlowLine(const std::string& with_token) override {
    Note("FetchFlowLine");
    if (on_fetch) on_fetch();
    token = with_token;
    return flow_line;
  }
  void StartVPN(const std::string&, const std::string& flow,
                const std::string& methods, bool deep) override {
    Note("StartVPN");
    started_flow_line = flow;
    pattern = methods;
    deep_scan = deep;
  }
  void StopVPN() override { Note("StopVPN"); }
  bool StartTunnel() override {
    Note("StartTunnel");
    return tunnel_starts;
  }
  void StopTunnel() override { Note("StopTunnel"); }
  bool Move(const std::string& move) override {
    Note(move);
    return move_starts;
  }
  long long MeasurePing() override { return 42; }
  std::string CountryCode() override { return "de"; }
  std::string Login(const std::string&, const std::string&,
                    const std::string& about) override {
    Note("Login");
    device = about;
    return login_answer;
  }
  std::string LoginByCode(const std::string&,
                          const std::string& about) override {
    Note("LoginByCode");
    device = about;
    return login_answer;
  }

 private:
  void Note(const std::string& call) {
    std::lock_guard<std::mutex> lock(mutex_);
    calls_.push_back(call);
  }

  std::mutex mutex_;
  std::vector<std::string> calls_;
  std::function<void(const std::string&)> handler_;
};

// A FlowLine with two built-in methods (the first on) and a premium one.
inline std::string SampleFlowLine() {
  return R"({"flowLine": [
    {"label": "Fast", "description": "quick", "enabled": true},
    {"label": "Steady", "enabled": false},
    {"label": "Gold", "kind": "premium", "planName": "Plus", "enabled": true}
  ]})";
}

}  // namespace defyx_test
