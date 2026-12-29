#include <future>

#include "engine_fixture.h"

using defyx_test::EngineFixture;

TEST(ConnectStartsTheCoreWithTheMethodsThatAreOn) {
  EngineFixture f;
  f.Start();
  EXPECT_EQ(f.engine.Connect(), std::string());
  f.engine.WaitIdle();
  EXPECT(f.core.Called("StartVPN"));
  EXPECT_EQ(f.core.pattern, std::string("Fast,Gold"));
  EXPECT(f.core.started_flow_line.find("\"reports\":false") !=
         std::string::npos);
  EXPECT_EQ(f.State(), std::string("connecting"));
}

TEST(TheCoresLinesMakeTheStatus) {
  EngineFixture f;
  f.Start();
  f.engine.Connect();
  f.engine.WaitIdle();
  f.core.Say("Data: Config Numbers: 2");
  f.core.Say("Data: Config index: 1");
  f.core.Say("Data: Config label: Fast");
  f.core.Say("Data: VPN connected");
  f.engine.WaitIdle();
  const defyx_cli::Status status = f.engine.GetStatus();
  EXPECT_EQ(f.State(), std::string("connected"));
  EXPECT_EQ(status.method, std::string("Fast"));
  EXPECT_EQ(status.step, 1);
  EXPECT_EQ(status.steps, 2);
  EXPECT_EQ(status.since, 1000LL);
  EXPECT_EQ(status.ping, 42LL);
  EXPECT_EQ(status.country, std::string("de"));
  EXPECT(!f.core.Called("StartTunnel"));
}

TEST(EveryMethodFailingStopsTheCore) {
  EngineFixture f;
  f.Start();
  f.engine.Connect();
  f.engine.WaitIdle();
  f.core.Say("Data: VPN failed");
  f.engine.WaitIdle();
  EXPECT_EQ(f.State(), std::string("failed"));
  EXPECT(!f.engine.GetStatus().error.empty());
  EXPECT(f.core.Called("StopVPN"));
}

TEST(DisconnectStopsTheCore) {
  EngineFixture f;
  f.Start();
  f.Connect();
  f.engine.Disconnect();
  f.engine.WaitIdle();
  EXPECT_EQ(f.State(), std::string("disconnected"));
  EXPECT(f.core.Called("StopVPN"));
  EXPECT(!f.core.Called("StopTunnel"));
}

TEST(ADisconnectDuringTheFetchStartsNothing) {
  EngineFixture f;
  std::promise<void> release;
  std::shared_future<void> released = release.get_future().share();
  f.core.on_fetch = [released]() { released.wait(); };
  f.engine.Connect();
  f.engine.Disconnect();
  EXPECT_EQ(f.State(), std::string("disconnecting"));
  release.set_value();
  f.engine.WaitIdle();
  EXPECT(!f.core.Called("StartVPN"));
  EXPECT_EQ(f.State(), std::string("disconnected"));
}

TEST(WithoutAFlowLineTheConnectFails) {
  EngineFixture f;
  f.core.flow_line = "";
  f.engine.Connect();
  f.engine.WaitIdle();
  EXPECT_EQ(f.State(), std::string("failed"));
  EXPECT(f.engine.GetStatus().error.find("FlowLine") != std::string::npos);
  EXPECT(!f.core.Called("StartVPN"));
}

TEST(TheProxyStoppingEndsTheConnection) {
  EngineFixture f;
  f.Start();
  f.Connect();
  f.core.Say("Data: VPN stopped");
  f.engine.WaitIdle();
  EXPECT_EQ(f.State(), std::string("disconnected"));
  EXPECT_EQ(f.engine.GetStatus().error, std::string("the connection ended"));
}

TEST(LinesAfterADisconnectChangeNothing) {
  EngineFixture f;
  f.Start();
  f.Connect();
  f.engine.Disconnect();
  f.engine.WaitIdle();
  f.core.Say("Data: VPN connected");
  f.engine.WaitIdle();
  EXPECT_EQ(f.State(), std::string("disconnected"));
}

TEST(AnExpiredTokenSignsOut) {
  EngineFixture f;
  f.account.Save("a@example.com", "token");
  f.Start();
  EXPECT_EQ(f.core.token, std::string("token"));
  f.core.Say("Data: Token expired");
  f.engine.WaitIdle();
  EXPECT(!f.account.SignedIn());
  EXPECT_EQ(f.core.token, std::string());
  EXPECT(f.engine.GetStatus().error.find("expired") != std::string::npos);
}

TEST(AtLeastOneMethodStaysOn) {
  EngineFixture f;
  f.Start();
  const std::string error =
      f.engine.ChangeMethods([](std::vector<defyx_cli::Method>& methods) {
        for (auto& method : methods) method.enabled = false;
        return std::string();
      });
  EXPECT(error.find("at least one") != std::string::npos);
  f.engine.ChangeMethods([](std::vector<defyx_cli::Method>& methods) {
    methods[0].enabled = false;
    methods[1].enabled = true;
    return std::string();
  });
  f.engine.Connect();
  f.engine.WaitIdle();
  EXPECT_EQ(f.core.pattern, std::string("Steady,Gold"));
}

TEST(AMoveConnectsAgain) {
  EngineFixture f;
  f.Start();
  f.Connect();
  EXPECT(f.engine.Move("nextConfig"));
  EXPECT(f.core.Called("nextConfig"));
  EXPECT_EQ(f.State(), std::string("connecting"));
  EXPECT_EQ(f.engine.GetStatus().since, 0LL);
  EXPECT_EQ(f.engine.GetStatus().ping, 0LL);
  f.core.Say("Data: VPN connected");
  f.engine.WaitIdle();
  EXPECT_EQ(f.State(), std::string("connected"));
}

TEST(ConnectingTwiceStartsOnce) {
  EngineFixture f;
  f.Start();
  f.Connect();
  EXPECT_EQ(f.engine.Connect(), std::string());
  f.engine.WaitIdle();
  int starts = 0;
  for (const std::string& call : f.core.Calls()) starts += call == "StartVPN";
  EXPECT_EQ(starts, 1);
}
