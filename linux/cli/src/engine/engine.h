#pragma once

#include <functional>
#include <mutex>
#include <string>
#include <vector>

#include "common/task_queue.h"
#include "core/core_port.h"
#include "engine/account.h"
#include "engine/flowline_store.h"
#include "engine/methods.h"
#include "engine/progress.h"
#include "engine/settings.h"
#include "engine/status.h"

namespace defyx_cli {

struct EngineOptions {
  // The folder the core keeps what it learns in.
  std::string cache_dir;
  // Whether this process may bring up the tunnel (it runs as root).
  bool may_tunnel = false;
  // Seconds since 1970; the tests set their own clock.
  std::function<long long()> clock;
};

// Connects and disconnects through the core, and follows its progress lines.
// Every step that touches the core runs on one queue, one after another;
// Status never waits for them.
class Engine {
 public:
  Engine(CorePort& core, SettingsStore& settings, AccountStore& account,
         FlowLineStore& flow_line, EngineOptions options);

  // Hooks up the core and fetches the FlowLine in the background.
  void Start(bool verbose);

  // Starts connecting; nothing to do while connecting or connected. An error
  // to show when it can't start.
  std::string Connect();
  // Starts disconnecting; nothing to do when not connected.
  void Disconnect();
  // Disconnects and waits until the core and the tunnel are down.
  void Shutdown();
  // A move to another method or config (see CorePort::Move). False when
  // there is no connection or the core didn't start it.
  bool Move(const std::string& move);

  Status GetStatus() const;
  // Measures the connection's ping and country again and returns the status.
  Status Measure();

  // The methods as the user has them.
  std::vector<Method> Methods() const;
  // Changes the methods and keeps the user's choices. An error to show, or
  // empty when changed; at least one method must stay on.
  std::string ChangeMethods(
      const std::function<std::string(std::vector<Method>&)>& change);
  // Goes back to the FlowLine's own order and switches.
  void ResetMethods();
  // Fetches the FlowLine now. False when none came.
  bool RefreshFlowLine();
  // After a premium sign-out: the account's methods go.
  void DropAccountMethods();

  // Called by the core, on its own threads, with each progress line.
  void HandleProgress(const std::string& line);
  // Waits until every queued step has run, for the tests.
  void WaitIdle();

 private:
  bool IsAttempt(int attempt) const;
  void RunConnect(int attempt);
  void RunDisconnect(int attempt);
  void OnEvent(const Progress& progress);
  void OnConnecting();
  // From connected to connecting, forgetting what was measured; mutex_ held.
  void LeaveConnected();
  void OnConnected();
  // The connection or attempt ended: kFailed stops the core as well,
  // kDisconnected leaves it.
  void OnEnded(State state, const std::string& error);
  void OnTokenExpired();
  void Probe(int attempt);
  // Measures ping and country, kept while the connection is still attempt's.
  void Remeasure(int attempt);
  void Fail(int attempt, const std::string& error);
  void StopTunnelIfUp();

  CorePort& core_;
  SettingsStore& settings_;
  AccountStore& account_;
  FlowLineStore& flow_line_;
  const EngineOptions options_;
  bool verbose_ = false;

  mutable std::mutex mutex_;
  Status status_;
  // Goes up with each connect and disconnect, so steps of an older one stop.
  int attempt_ = 0;
  // Only touched on queue_.
  bool tunnel_up_ = false;

  // Slow looks that must not hold up a disconnect: ping, country, FlowLine.
  // Declared before queue_, whose steps post to it, so it outlives queue_.
  TaskQueue probes_;
  TaskQueue queue_;
};

}  // namespace defyx_cli
