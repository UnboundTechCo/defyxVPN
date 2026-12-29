#include <sys/stat.h>

#include "common/files.h"
#include "engine/account.h"
#include "test.h"

using defyx_cli::ParseLoginAnswer;

TEST(OlderCoresAnswerWithABareToken) {
  const auto result = ParseLoginAnswer("  abc.def  \n");
  EXPECT_EQ(result.token, std::string("abc.def"));
  EXPECT(result.error.empty());
}

TEST(NewerCoresAnswerWithJson) {
  const auto result =
      ParseLoginAnswer(R"({"access_token": "tok", "expires_in": 0})");
  EXPECT_EQ(result.token, std::string("tok"));
  const auto refused = ParseLoginAnswer(R"({"error": " wrong password "})");
  EXPECT(refused.token.empty());
  EXPECT_EQ(refused.error, std::string("wrong password"));
}

TEST(NoTokenIsAFailedSignIn) {
  EXPECT(!ParseLoginAnswer("").error.empty());
  EXPECT(!ParseLoginAnswer("{}").error.empty());
  EXPECT(!ParseLoginAnswer("{broken").error.empty());
}

TEST(TheTokensExpiryIsRead) {
  // {"exp": 1900000000} in base64url, as a JWT's claims.
  EXPECT_EQ(defyx_cli::TokenExpiry("x.eyJleHAiOjE5MDAwMDAwMDB9.y"),
            1900000000LL);
  EXPECT_EQ(defyx_cli::TokenExpiry("not-a-jwt"), 0LL);
}

TEST(TheDeviceIsDescribedWithoutTokenMode) {
  const auto device = defyx_cli::Json::parse(defyx_cli::DeviceJson());
  EXPECT_EQ(device["os"].get<std::string>(), std::string("linux"));
  EXPECT(!device.contains("token_mode"));
}

TEST(TheSignInIsKeptPrivately) {
  const std::string path = defyx_test::TempDir() + "/account.json";
  {
    defyx_cli::AccountStore store(path);
    EXPECT(!store.SignedIn());
    EXPECT(store.Save("a@example.com", "secret-token"));
  }
  defyx_cli::AccountStore store(path);
  EXPECT(store.SignedIn());
  EXPECT_EQ(store.Email(), std::string("a@example.com"));
  EXPECT(store.Summary().dump().find("secret-token") == std::string::npos);
  struct stat info;
  EXPECT(stat(path.c_str(), &info) == 0 && (info.st_mode & 0777) == 0600);
  EXPECT(store.Forget());
  EXPECT(!store.Forget());
  EXPECT(defyx_cli::ReadFile(path).find("secret-token") == std::string::npos);
}
