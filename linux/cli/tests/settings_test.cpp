#include <sys/stat.h>

#include "engine/settings.h"
#include "test.h"

using defyx_cli::Settings;
using defyx_cli::SetSetting;

TEST(SettingsStartPrivateAndInProxyMode) {
  const Settings settings;
  EXPECT_EQ(settings.mode, std::string("proxy"));
  EXPECT(!settings.reports);
  EXPECT(!settings.deep_scan);
  EXPECT(!settings.auto_connect);
}

TEST(SettingsAreSetByTheirNames) {
  Settings settings;
  EXPECT_EQ(SetSetting(settings, "mode", "tun"), std::string());
  EXPECT_EQ(settings.mode, std::string("tun"));
  EXPECT_EQ(SetSetting(settings, "deep-scan", "on"), std::string());
  EXPECT(settings.deep_scan);
  EXPECT_EQ(SetSetting(settings, "reports", "yes"), std::string());
  EXPECT(settings.reports);
  EXPECT_EQ(SetSetting(settings, "auto-connect", "true"), std::string());
  EXPECT(settings.auto_connect);
  EXPECT_EQ(SetSetting(settings, "auto-connect", "off"), std::string());
  EXPECT(!settings.auto_connect);
}

TEST(WrongSettingsAreRefused) {
  Settings settings;
  EXPECT(!SetSetting(settings, "mode", "vpn").empty());
  EXPECT(!SetSetting(settings, "deep-scan", "maybe").empty());
  EXPECT(!SetSetting(settings, "colour", "red").empty());
  EXPECT_EQ(settings.mode, std::string("proxy"));
}

TEST(SettingsAreKeptInTheirFile) {
  const std::string path = defyx_test::TempDir() + "/settings.json";
  {
    defyx_cli::SettingsStore store(path);
    store.Update([](Settings& s) {
      s.mode = "tun";
      s.methods = {{"Fast", false}, {"Gold", true}};
    });
  }
  const Settings settings = defyx_cli::SettingsStore(path).Get();
  EXPECT_EQ(settings.mode, std::string("tun"));
  EXPECT_EQ(settings.methods.size(), 2u);
  EXPECT_EQ(settings.methods[1].label, std::string("Gold"));
  EXPECT(settings.methods[1].enabled);
  struct stat info;
  EXPECT(stat(path.c_str(), &info) == 0 && (info.st_mode & 0777) == 0600);
}

TEST(AnUnknownModeInTheFileIsProxy) {
  const Settings settings =
      Settings::FromJson(defyx_cli::Json::parse(R"({"mode": "weird"})"));
  EXPECT_EQ(settings.mode, std::string("proxy"));
}
