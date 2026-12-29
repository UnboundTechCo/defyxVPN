// How the engine follows the core's progress lines (the app's
// VpnEventHandler), each on the engine's queue.
#include "common/log.h"
#include "engine/engine.h"

namespace defyx_cli {
namespace {

// The FlowLine is fetched again after a connect once it is this old, as the
// app does (UPDATE_FLOWLINE_PERIOD).
constexpr long long kFlowLineRefreshSeconds = 100;

}  // namespace

void Engine::HandleProgress(const std::string& line) {
  if (verbose_) Log("core: " + line);
  const Progress progress = ParseProgress(line);
  if (progress.event == CoreEvent::kNone) return;
  queue_.Post([this, progress]() { OnEvent(progress); });
}

void Engine::OnEvent(const Progress& progress) {
  switch (progress.event) {
    case CoreEvent::kMethod:
    case CoreEvent::kStep:
    case CoreEvent::kSteps: {
      std::lock_guard<std::mutex> lock(mutex_);
      if (!status_.Active()) return;
      if (progress.event == CoreEvent::kMethod) status_.method = progress.text;
      if (progress.event == CoreEvent::kStep) status_.step = progress.number;
      if (progress.event == CoreEvent::kSteps) status_.steps = progress.number;
      return;
    }
    case CoreEvent::kConnecting:
      return OnConnecting();
    case CoreEvent::kConnected:
      return OnConnected();
    case CoreEvent::kFailed:
      return OnEnded(State::kFailed, "every connection method failed");
    case CoreEvent::kCancelled:
      return OnEnded(State::kDisconnected, "the attempt was cancelled");
    case CoreEvent::kStopped:
      return OnEnded(State::kDisconnected, "the connection ended");
    case CoreEvent::kGroupFailed:
      return Log("a method failed, trying the next one");
    case CoreEvent::kTokenExpired:
      return OnTokenExpired();
    case CoreEvent::kNone:
      return;
  }
}

void Engine::OnConnecting() {
  std::lock_guard<std::mutex> lock(mutex_);
  LeaveConnected();
}

void Engine::LeaveConnected() {
  if (status_.state != State::kConnected) return;
  // A move, or the core trying again: connected no longer.
  status_.state = State::kConnecting;
  status_.since = 0;
  status_.ping = 0;
  status_.country.clear();
}

void Engine::OnConnected() {
  int attempt = 0;
  std::string mode;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (status_.state != State::kConnecting) return;
    attempt = attempt_;
    mode = status_.mode;
  }
  // Asked again after each move: the core keeps a tunnel that is still
  // right and resets what it held.
  if (mode == kModeTunnel) {
    tunnel_up_ = core_.StartTunnel();
    if (!tunnel_up_) {
      core_.StopVPN();
      return Fail(attempt, "the tunnel could not start");
    }
  }
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (attempt != attempt_) return;
    status_.state = State::kConnected;
    status_.since = options_.clock();
    status_.error.clear();
    Log("connected with " + status_.method);
  }
  probes_.Post([this, attempt]() { Probe(attempt); });
}

void Engine::OnEnded(State state, const std::string& error) {
  int attempt = 0;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (!status_.Active()) return;
    attempt = attempt_;
  }
  StopTunnelIfUp();
  if (state == State::kFailed) core_.StopVPN();
  std::lock_guard<std::mutex> lock(mutex_);
  if (attempt != attempt_) return;
  const std::string mode = status_.mode;
  status_ = Status();
  status_.state = state;
  status_.mode = mode;
  status_.error = error;
  Log(error);
}

void Engine::OnTokenExpired() {
  // The CLI's token is long-lived: once refused, it is signed out.
  if (!account_.Forget()) return;
  flow_line_.DropAccountMethods();
  {
    std::lock_guard<std::mutex> lock(mutex_);
    status_.error = "the premium sign-in has expired: sign in again";
  }
  Log("the premium sign-in has expired");
  probes_.Post([this]() { RefreshFlowLine(); });
}

void Engine::Probe(int attempt) {
  Remeasure(attempt);
  if (options_.clock() - flow_line_.FetchedAt() >= kFlowLineRefreshSeconds) {
    RefreshFlowLine();
  }
}

Status Engine::Measure() {
  int attempt = 0;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (status_.state != State::kConnected) return status_;
    attempt = attempt_;
  }
  Remeasure(attempt);
  return GetStatus();
}

void Engine::Remeasure(int attempt) {
  const long long ping = core_.MeasurePing();
  const std::string country = core_.CountryCode();
  std::lock_guard<std::mutex> lock(mutex_);
  if (attempt != attempt_ || status_.state != State::kConnected) return;
  status_.ping = ping > 0 ? ping : 0;
  status_.country = country == "xx" ? "" : country;
}

}  // namespace defyx_cli
