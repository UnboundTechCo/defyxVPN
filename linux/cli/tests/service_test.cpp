#include "service_fixture.h"

using defyx_cli::Json;
using defyx_test::ServiceFixture;

TEST(UnknownCommandsAreRefused) {
  ServiceFixture f;
  EXPECT(!f.Ask({{"cmd", "explode"}})["ok"].get<bool>());
  EXPECT(!f.Ask(Json::array())["ok"].get<bool>());
}

TEST(StatusSaysTheStateAndTheAccount) {
  ServiceFixture f;
  const Json reply = f.Ask({{"cmd", "status"}});
  EXPECT(reply["ok"].get<bool>());
  EXPECT_EQ(reply["status"]["state"].get<std::string>(),
            std::string("disconnected"));
  EXPECT(!reply["account"]["signed_in"].get<bool>());
}

TEST(MethodsAreSwitchedAndMovedByName) {
  ServiceFixture f;
  Json reply = f.Ask({{"cmd", "methods.enable"}, {"names", {"steady"}}});
  EXPECT(reply["methods"][1]["enabled"].get<bool>());
  reply = f.Ask({{"cmd", "methods.move"}, {"name", "Gold"}, {"to", 1}});
  EXPECT_EQ(reply["methods"][0]["label"].get<std::string>(),
            std::string("Gold"));
  reply = f.Ask({{"cmd", "methods.disable"}, {"names", {"Nope"}}});
  EXPECT(!reply["ok"].get<bool>());
  reply = f.Ask({{"cmd", "methods.reset"}});
  EXPECT_EQ(reply["methods"][0]["label"].get<std::string>(),
            std::string("Fast"));
}

TEST(SettingsAreChangedByKey) {
  ServiceFixture f;
  Json reply = f.Ask({{"cmd", "settings.set"}, {"key", "deep-scan"},
                      {"value", "on"}});
  EXPECT(reply["settings"]["deep_scan"].get<bool>());
  EXPECT(!reply["settings"].contains("methods"));
  reply = f.Ask({{"cmd", "settings.set"}, {"key", "mode"}, {"value", "x"}});
  EXPECT(!reply["ok"].get<bool>());
}

TEST(ASignInKeepsTheTokenAndFetchesTheMethods) {
  ServiceFixture f;
  f.core.login_answer = R"({"access_token": "tok"})";
  const Json reply = f.Ask(
      {{"cmd", "login"}, {"email", "a@example.com"}, {"password", "pw"}});
  EXPECT(reply["ok"].get<bool>());
  EXPECT(reply["account"]["signed_in"].get<bool>());
  EXPECT_EQ(reply["account"]["methods"].size(), 1u);
  EXPECT_EQ(f.core.token, std::string("tok"));
  EXPECT(reply.dump().find("tok\"") == std::string::npos);
  EXPECT(Json::parse(f.core.device)["os"] == "linux");
}

TEST(ARefusedSignInSaysWhy) {
  ServiceFixture f;
  f.core.login_answer = R"({"error": "wrong password"})";
  const Json reply = f.Ask({{"cmd", "login.code"}, {"code", "123"}});
  EXPECT_EQ(reply["error"].get<std::string>(), std::string("wrong password"));
  EXPECT(!f.account.SignedIn());
  EXPECT(!f.Ask({{"cmd", "login"}, {"email", "a@b.c"}})["ok"].get<bool>());
}

TEST(SigningOutForgetsTheToken) {
  ServiceFixture f;
  f.account.Save("", "tok");
  EXPECT(f.Ask({{"cmd", "logout"}})["ok"].get<bool>());
  EXPECT(!f.account.SignedIn());
  EXPECT(!f.Ask({{"cmd", "logout"}})["ok"].get<bool>());
}

TEST(MovesNeedAConnection) {
  ServiceFixture f;
  EXPECT(!f.Ask({{"cmd", "move"}, {"move", "nextConfig"}})["ok"].get<bool>());
  EXPECT(!f.Ask({{"cmd", "move"}, {"move", "jump"}})["ok"].get<bool>());
  f.Connect();
  EXPECT(f.Ask({{"cmd", "move"}, {"move", "nextStep"}})["ok"].get<bool>());
}
