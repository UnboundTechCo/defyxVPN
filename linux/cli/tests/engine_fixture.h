#pragma once

#include <string>

#include "engine/engine.h"
#include "fake_core.h"
#include "test.h"

namespace defyx_test {

// An engine on a fake core, with its files in a folder of its own.
struct EngineFixture {
  explicit EngineFixture(bool may_tunnel = false)
      : engine(core, settings, account, flow_line,
               {dir + "/cache", may_tunnel, [this]() { return now; }}) {
    core.flow_line = SampleFlowLine();
  }

  // Starts the engine and waits for its first FlowLine.
  void Start() {
    engine.Start(false);
    engine.WaitIdle();
  }

  // Connects and has the core say it connected with method.
  void Connect(const std::string& method = "Fast") {
    engine.Connect();
    engine.WaitIdle();
    core.Say("Data: Config label: " + method);
    core.Say("Data: VPN connected");
    engine.WaitIdle();
  }

  std::string State() { return defyx_cli::StateName(engine.GetStatus().state); }

  std::string dir = TempDir();
  long long now = 1000;
  FakeCore core;
  defyx_cli::SettingsStore settings{dir + "/settings.json"};
  defyx_cli::AccountStore account{dir + "/account.json"};
  defyx_cli::FlowLineStore flow_line{dir + "/flowline.json"};
  defyx_cli::Engine engine;
};

}  // namespace defyx_test
