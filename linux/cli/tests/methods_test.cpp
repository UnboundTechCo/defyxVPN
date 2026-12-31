#include "engine/methods.h"
#include "fake_core.h"
#include "test.h"

using defyx_cli::Arrange;
using defyx_cli::Json;
using defyx_cli::Method;
using defyx_cli::MethodsOf;
using defyx_cli::PatternOf;

namespace {

std::vector<Method> Sample() {
  return MethodsOf(Json::parse(defyx_test::SampleFlowLine())["flowLine"]);
}

}  // namespace

TEST(MethodsComeFromTheFlowLine) {
  const auto methods = Sample();
  EXPECT_EQ(methods.size(), 3u);
  EXPECT_EQ(methods[0].label, std::string("Fast"));
  EXPECT_EQ(methods[0].description, std::string("quick"));
  EXPECT_EQ(methods[0].section, std::string("builtin"));
  EXPECT(methods[0].enabled);
  EXPECT(!methods[1].enabled);
  EXPECT_EQ(methods[2].section, std::string("premium"));
  EXPECT_EQ(methods[2].plan, std::string("Plus"));
}

TEST(SectionsFollowTheApp) {
  const auto methods = MethodsOf(Json::parse(R"([
    {"label": "A", "isPremium": true}, {"label": "B", "isMarket": true},
    {"label": "C", "kind": "trial"}, {"label": "D", "kind": "builtin"},
    {"label": ""}, "not a method"])"));
  EXPECT_EQ(methods.size(), 4u);
  EXPECT_EQ(methods[0].section, std::string("premium"));
  EXPECT_EQ(methods[1].section, std::string("market"));
  EXPECT_EQ(methods[2].section, std::string("rewards"));
  EXPECT_EQ(methods[3].section, std::string("builtin"));
}

TEST(ThePatternHasTheMethodsThatAreOnAndLast) {
  auto methods = Sample();
  EXPECT_EQ(PatternOf(methods, 0), std::string("Fast,Gold"));
  methods[2].expires = "2020-01-01T00:00:00Z";
  EXPECT_EQ(PatternOf(methods, 1700000000), std::string("Fast"));
  EXPECT(!methods[2].ExpiredAt(1500000000));
}

TEST(TheUsersOrderAndSwitchesWin) {
  const auto methods = Arrange(Sample(), {{"Steady", true}, {"Fast", false}});
  EXPECT_EQ(methods.size(), 3u);
  EXPECT_EQ(methods[0].label, std::string("Steady"));
  EXPECT(methods[0].enabled);
  EXPECT_EQ(methods[1].label, std::string("Fast"));
  EXPECT(!methods[1].enabled);
  // Gold is new to the user: it keeps the FlowLine's place and switch.
  EXPECT_EQ(methods[2].label, std::string("Gold"));
  EXPECT(methods[2].enabled);
}

TEST(NewMethodsKeepTheFlowLinesPlace) {
  const auto flow = MethodsOf(Json::parse(
      R"([{"label": "New", "enabled": true}, {"label": "Old"}])"));
  const auto methods = Arrange(flow, {{"Old", true}, {"Gone", true}});
  EXPECT_EQ(methods.size(), 2u);
  EXPECT_EQ(methods[0].label, std::string("New"));
  EXPECT_EQ(methods[1].label, std::string("Old"));
}

TEST(AccountMethodsCanBeLeftOut) {
  const Json flow = Json::parse(defyx_test::SampleFlowLine())["flowLine"];
  const Json kept = defyx_cli::WithoutAccountMethods(flow);
  EXPECT_EQ(kept.size(), 2u);
  EXPECT_EQ(kept[1]["label"].get<std::string>(), std::string("Steady"));
}

TEST(MethodsAreFoundByLabelOrNumber) {
  const auto methods = Sample();
  EXPECT_EQ(defyx_cli::FindMethod(methods, "steady"), 1);
  EXPECT_EQ(defyx_cli::FindMethod(methods, "3"), 2);
  EXPECT_EQ(defyx_cli::FindMethod(methods, "9"), -1);
  EXPECT_EQ(defyx_cli::FindMethod(methods, "Nothing"), -1);
}

TEST(TheCoreGetsTheMethodsWithTheConsent) {
  const Json flow = Json::parse(R"([{"label": "A"}])");
  const Json wrapped = Json::parse(defyx_cli::CoreFlowLine(flow, true));
  EXPECT(wrapped["reports"].get<bool>());
  EXPECT_EQ(wrapped["methods"], flow);
}
