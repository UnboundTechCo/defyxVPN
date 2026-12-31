#include <algorithm>

#include "engine_fixture.h"

using defyx_test::EngineFixture;

namespace {

void UseTunnel(EngineFixture& f) {
  f.settings.Update([](defyx_cli::Settings& s) { s.mode = "tun"; });
}

// The place of call among the core's calls; -1 when it wasn't made.
long PlaceOf(defyx_test::FakeCore& core, const std::string& call) {
  const auto calls = core.Calls();
  const auto found = std::find(calls.begin(), calls.end(), call);
  return found == calls.end() ? -1 : found - calls.begin();
}

}  // namespace

TEST(TunModeNeedsRoot) {
  EngineFixture f(false);
  UseTunnel(f);
  EXPECT(f.engine.Connect().find("root") != std::string::npos);
  EXPECT_EQ(f.State(), std::string("disconnected"));
}

TEST(TunModeBringsTheTunnelUpOnceConnected) {
  EngineFixture f(true);
  UseTunnel(f);
  f.Start();
  f.Connect();
  EXPECT(f.core.Called("StartTunnel"));
  EXPECT_EQ(f.State(), std::string("connected"));
  f.engine.Disconnect();
  f.engine.WaitIdle();
  EXPECT(PlaceOf(f.core, "StopTunnel") >= 0);
  EXPECT(PlaceOf(f.core, "StopTunnel") < PlaceOf(f.core, "StopVPN"));
}

TEST(ATunnelThatWontStartFails) {
  EngineFixture f(true);
  UseTunnel(f);
  f.core.tunnel_starts = false;
  f.Start();
  f.Connect();
  EXPECT_EQ(f.State(), std::string("failed"));
  EXPECT(f.core.Called("StopVPN"));
}

TEST(AFailureTakesTheTunnelDown) {
  EngineFixture f(true);
  UseTunnel(f);
  f.Start();
  f.Connect();
  f.core.Say("Data: VPN failed");
  f.engine.WaitIdle();
  EXPECT(f.core.Called("StopTunnel"));
  EXPECT_EQ(f.State(), std::string("failed"));
}

TEST(TheModeIsTheOneTheConnectionWasMadeIn) {
  EngineFixture f(true);
  f.Start();
  f.Connect();
  UseTunnel(f);
  f.core.Say("Data: VPN connecting");
  f.core.Say("Data: VPN connected");
  f.engine.WaitIdle();
  EXPECT(!f.core.Called("StartTunnel"));
  EXPECT_EQ(f.engine.GetStatus().mode, std::string("proxy"));
}
