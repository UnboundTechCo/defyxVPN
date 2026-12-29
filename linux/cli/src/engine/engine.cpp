#include "engine/engine.h"

#include <ctime>

#include "common/log.h"

namespace defyx_cli {
namespace {

// The local time's offset from UTC in hours, which the core guesses the
// region by.
float UtcOffsetHours() {
  const std::time_t now = std::time(nullptr);
  std::tm local{};
  localtime_r(&now, &local);
  return static_cast<float>(local.tm_gmtoff) / 3600.0f;
}

}  // namespace

Engine::Engine(CorePort& core, SettingsStore& settings, AccountStore& account,
               FlowLineStore& flow_line, EngineOptions options)
    : core_(core),
      settings_(settings),
      account_(account),
      flow_line_(flow_line),
      options_(std::move(options)) {}

void Engine::Start(bool verbose) {
  verbose_ = verbose;
  core_.SetProgressHandler(
      [this](const std::string& line) { HandleProgress(line); });
  core_.SetVerboseLogs(verbose);
  core_.SetCacheDir(options_.cache_dir);
  core_.SetTimeZone(UtcOffsetHours());
  queue_.Post([this]() {
    core_.SetAsnName();
    if (!RefreshFlowLine()) Log("could not fetch the FlowLine yet");
  });
}

std::string Engine::Connect() {
  const Settings settings = settings_.Get();
  if (settings.mode == kModeTunnel && !options_.may_tunnel) {
    return "tun mode needs root: run the daemon as root, or use proxy mode";
  }
  int attempt = 0;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    // Already on its way: nothing to start, and scripts may ask twice.
    if (status_.Active()) return {};
    if (status_.state == State::kDisconnecting) return "still disconnecting";
    status_ = Status();
    status_.state = State::kConnecting;
    status_.mode = settings.mode;
    attempt = ++attempt_;
  }
  Log("connecting in " + settings.mode + " mode");
  queue_.Post([this, attempt]() { RunConnect(attempt); });
  return {};
}

void Engine::RunConnect(int attempt) {
  if (flow_line_.Methods().empty()) RefreshFlowLine();
  if (!IsAttempt(attempt)) return;
  const Settings settings = settings_.Get();
  const Json flow_methods = flow_line_.Methods();
  const std::time_t now = options_.clock();
  std::string pattern =
      PatternOf(Arrange(MethodsOf(flow_methods), settings.methods), now);
  // Like the app: when none of the user's methods is left, the FlowLine's
  // own choice is tried.
  if (pattern.empty()) pattern = PatternOf(MethodsOf(flow_methods), now);
  if (pattern.empty()) {
    Fail(attempt, flow_methods.empty()
                      ? "no connection methods: the FlowLine could not be "
                        "fetched"
                      : "no connection method is on");
    return;
  }
  core_.StartVPN(options_.cache_dir,
                 CoreFlowLine(flow_methods, settings.reports), pattern,
                 settings.deep_scan);
}

void Engine::Disconnect() {
  int attempt = 0;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (!status_.Active()) {
      if (status_.state == State::kFailed) status_ = Status();
      return;
    }
    status_.state = State::kDisconnecting;
    attempt = ++attempt_;
  }
  Log("disconnecting");
  queue_.Post([this, attempt]() { RunDisconnect(attempt); });
}

void Engine::RunDisconnect(int attempt) {
  StopTunnelIfUp();
  core_.StopVPN();
  std::lock_guard<std::mutex> lock(mutex_);
  if (attempt != attempt_) return;
  status_ = Status();
  Log("disconnected");
}

void Engine::Shutdown() {
  core_.SetProgressHandler(nullptr);
  Disconnect();
  queue_.Drain();
}

bool Engine::Move(const std::string& move) {
  if (!GetStatus().Active()) return false;
  const bool started =
      queue_.Call<bool>([this, move]() { return core_.Move(move); });
  if (started) {
    std::lock_guard<std::mutex> lock(mutex_);
    LeaveConnected();
  }
  return started;
}

Status Engine::GetStatus() const {
  std::lock_guard<std::mutex> lock(mutex_);
  return status_;
}

std::vector<Method> Engine::Methods() const {
  return Arrange(MethodsOf(flow_line_.Methods()), settings_.Get().methods);
}

std::string Engine::ChangeMethods(
    const std::function<std::string(std::vector<Method>&)>& change) {
  std::vector<Method> methods = Methods();
  if (methods.empty()) {
    return "no methods yet: run 'defyx methods refresh' first";
  }
  const std::string error = change(methods);
  if (!error.empty()) return error;
  if (PatternOf(methods, options_.clock()).empty()) {
    return "at least one method must stay on";
  }
  if (!settings_.Update([&](Settings& s) { s.methods = ChoicesOf(methods); })) {
    return "could not save the settings";
  }
  return {};
}

void Engine::ResetMethods() {
  settings_.Update([](Settings& s) { s.methods.clear(); });
}

bool Engine::RefreshFlowLine() {
  const std::string flow_line = core_.FetchFlowLine(account_.Token());
  return !flow_line.empty() && flow_line_.Keep(flow_line, options_.clock());
}

void Engine::DropAccountMethods() { flow_line_.DropAccountMethods(); }

void Engine::WaitIdle() {
  queue_.Drain();
  probes_.Drain();
  queue_.Drain();
}

bool Engine::IsAttempt(int attempt) const {
  std::lock_guard<std::mutex> lock(mutex_);
  return attempt == attempt_;
}

void Engine::Fail(int attempt, const std::string& error) {
  std::lock_guard<std::mutex> lock(mutex_);
  if (attempt != attempt_) return;
  status_.state = State::kFailed;
  status_.error = error;
  Log("failed: " + error);
}

void Engine::StopTunnelIfUp() {
  if (!tunnel_up_) return;
  core_.StopTunnel();
  tunnel_up_ = false;
}

}  // namespace defyx_cli
