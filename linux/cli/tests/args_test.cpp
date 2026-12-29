#include <cstdlib>

#include "app/args.h"
#include "app/requests.h"
#include "test.h"

using defyx_cli::Args;
using defyx_cli::Json;

namespace {

Args Parse(std::vector<const char*> words) {
  words.insert(words.begin(), "defyx");
  Args args;
  std::string error;
  defyx_cli::ParseArgs(static_cast<int>(words.size()), words.data(), args,
                       error);
  return args;
}

Json Request(std::vector<const char*> words, std::string* error = nullptr) {
  Json request;
  std::string reason;
  if (!defyx_cli::BuildRequest(Parse(std::move(words)), request, reason)) {
    if (error) *error = reason;
    return Json();
  }
  return request;
}

}  // namespace

TEST(ArgsHaveACommandWordsAndOptions) {
  const Args args =
      Parse({"--json", "connect", "--wait", "--timeout", "30", "x"});
  EXPECT_EQ(args.command, std::string("connect"));
  EXPECT(args.Has("json"));
  EXPECT(args.Has("wait"));
  EXPECT_EQ(args.Value("timeout"), std::string("30"));
  EXPECT_EQ(args.Word(0), std::string("x"));
  EXPECT_EQ(Parse({"daemon", "--core=/x.so"}).Value("core"),
            std::string("/x.so"));
}

TEST(AnOptionWithoutItsValueIsWrongUsage) {
  const char* argv[] = {"defyx", "status", "--socket"};
  Args args;
  std::string error;
  EXPECT(!defyx_cli::ParseArgs(3, argv, args, error));
  EXPECT(!error.empty());
}

TEST(CommandsBecomeRequests) {
  EXPECT_EQ(Request({"status"})["cmd"], "status");
  EXPECT_EQ(Request({"next"})["move"], "nextConfig");
  EXPECT_EQ(Request({"previous", "method"})["move"], "previousStep");
  EXPECT_EQ(Request({"methods"})["cmd"], "methods");
  const Json enable = Request({"methods", "enable", "A", "B"});
  EXPECT_EQ(enable["cmd"], "methods.enable");
  EXPECT_EQ(enable["names"].size(), 2u);
  const Json move = Request({"methods", "move", "A", "2"});
  EXPECT_EQ(move["to"], 2);
  EXPECT_EQ(Request({"settings", "set", "reports", "on"})["key"], "reports");
}

TEST(WrongCommandsSayWhy) {
  std::string error;
  EXPECT(Request({"fly"}, &error).is_null());
  EXPECT(error.find("unknown") != std::string::npos);
  EXPECT(Request({"next", "server"}, &error).is_null());
  EXPECT(Request({"methods", "move", "A"}, &error).is_null());
  EXPECT(Request({"settings", "set", "mode"}, &error).is_null());
}

TEST(TunModeOverSshNeedsYes) {
  setenv("SSH_CONNECTION", "1.2.3.4 5 6.7.8.9 22", 1);
  std::string error;
  EXPECT(Request({"settings", "set", "mode", "tun"}, &error).is_null());
  EXPECT(error.find("--yes") != std::string::npos);
  EXPECT_EQ(Request({"settings", "set", "mode", "tun", "--yes"})["value"],
            "tun");
  unsetenv("SSH_CONNECTION");
  EXPECT_EQ(Request({"settings", "set", "mode", "tun"})["value"], "tun");
}
