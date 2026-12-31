#include <sstream>

#include "app/printer.h"
#include "test.h"

using defyx_cli::Json;

namespace {

std::string Print(const std::string& command, const Json& reply) {
  std::ostringstream out;
  std::ostringstream err;
  defyx_cli::PrintReply(command, reply, out, err);
  return out.str() + err.str();
}

bool Has(const std::string& text, const std::string& part) {
  return text.find(part) != std::string::npos;
}

}  // namespace

TEST(TimesAreShownAsHowLongAgo) {
  EXPECT_EQ(defyx_cli::Ago(5), std::string("5s"));
  EXPECT_EQ(defyx_cli::Ago(125), std::string("2m"));
  EXPECT_EQ(defyx_cli::Ago(3 * 3600 + 60), std::string("3h 1m"));
  EXPECT_EQ(defyx_cli::Ago(50 * 3600), std::string("2d 2h"));
}

TEST(TheStatusIsShownForPeople) {
  const Json reply = {
      {"ok", true},
      {"status",
       {{"state", "connected"}, {"mode", "proxy"},
        {"proxy", "socks5://127.0.0.1:5000"}, {"method", "Fast"},
        {"step", 1}, {"steps", 3}, {"country", "de"}, {"ping", 80}}},
      {"account", {{"signed_in", true}, {"email", "a@example.com"}}}};
  const std::string text = Print("status", reply);
  EXPECT(Has(text, "connected"));
  EXPECT(Has(text, "Fast (1 of 3)"));
  EXPECT(Has(text, "socks5://127.0.0.1:5000"));
  EXPECT(Has(text, "ping 80 ms"));
  EXPECT(Has(text, "signed in as a@example.com"));
}

TEST(MethodsAreListedInOrder) {
  const Json reply = {
      {"ok", true},
      {"methods",
       {{{"label", "Fast"}, {"section", "builtin"}, {"enabled", true}},
        {{"label", "Gold"}, {"section", "premium"}, {"plan", "Plus"},
         {"enabled", false}}}}};
  const std::string text = Print("methods", reply);
  EXPECT(Has(text, "  1  [on]  Fast"));
  EXPECT(Has(text, "  2  [off] Gold  (premium, Plus)"));
}

TEST(FailuresGoToErrors) {
  std::ostringstream out;
  std::ostringstream err;
  defyx_cli::PrintReply("connect", {{"ok", false}, {"error", "no"}}, out, err);
  EXPECT(out.str().empty());
  EXPECT_EQ(err.str(), std::string("defyx: no\n"));
}
