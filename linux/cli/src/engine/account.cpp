#include "engine/account.h"

#include <cstdint>
#include <sstream>

#include "common/files.h"

namespace defyx_cli {
namespace {

std::string Trim(const std::string& text) {
  const size_t start = text.find_first_not_of(" \t\r\n");
  if (start == std::string::npos) return {};
  const size_t end = text.find_last_not_of(" \t\r\n");
  return text.substr(start, end - start + 1);
}

// The value of KEY="value" in an os-release file.
std::string OsReleaseValue(const std::string& text, const std::string& key) {
  std::istringstream lines(text);
  for (std::string line; std::getline(lines, line);) {
    if (line.compare(0, key.size() + 1, key + "=") != 0) continue;
    std::string value = Trim(line.substr(key.size() + 1));
    if (value.size() >= 2 && value.front() == '"' && value.back() == '"') {
      value = value.substr(1, value.size() - 2);
    }
    return value;
  }
  return {};
}

std::string Base64UrlDecode(const std::string& text) {
  std::string out;
  uint32_t bits = 0;
  int count = 0;
  for (char c : text) {
    int value = -1;
    if (c >= 'A' && c <= 'Z') value = c - 'A';
    if (c >= 'a' && c <= 'z') value = c - 'a' + 26;
    if (c >= '0' && c <= '9') value = c - '0' + 52;
    if (c == '-' || c == '+') value = 62;
    if (c == '_' || c == '/') value = 63;
    if (value < 0) continue;
    bits = (bits << 6) | static_cast<uint32_t>(value);
    count += 6;
    if (count >= 8) {
      count -= 8;
      out.push_back(static_cast<char>((bits >> count) & 0xff));
    }
  }
  return out;
}

}  // namespace

LoginResult ParseLoginAnswer(const std::string& answer) {
  const std::string text = Trim(answer);
  if (text.empty()) return {{}, "sign-in failed"};
  if (text.front() != '{') return {text, {}};
  const Json json = Json::parse(text, nullptr, false);
  if (!json.is_object()) return {{}, "sign-in failed"};
  const std::string error = Trim(json.value("error", std::string()));
  if (!error.empty()) return {{}, error};
  const std::string token = json.value("access_token", std::string());
  if (token.empty()) return {{}, "sign-in failed"};
  return {token, {}};
}

std::string DeviceJson() {
  Json device = {{"os", "linux"}};
  std::string id = Trim(ReadFile("/etc/machine-id"));
  if (id.empty()) id = Trim(ReadFile("/var/lib/dbus/machine-id"));
  if (!id.empty()) device["device_id"] = id;
  const std::string name =
      OsReleaseValue(ReadFile("/etc/os-release"), "PRETTY_NAME");
  if (!name.empty()) device["device_name"] = name;
  return device.dump();
}

long long TokenExpiry(const std::string& token) {
  const size_t first = token.find('.');
  const size_t second = token.find('.', first + 1);
  if (first == std::string::npos || second == std::string::npos) return 0;
  const Json claims = Json::parse(
      Base64UrlDecode(token.substr(first + 1, second - first - 1)), nullptr,
      false);
  if (!claims.is_object()) return 0;
  const auto exp = claims.find("exp");
  return exp != claims.end() && exp->is_number() ? exp->get<long long>() : 0;
}

AccountStore::AccountStore(std::string path) : path_(std::move(path)) {
  const Json saved = ReadJsonFile(path_);
  email_ = saved.value("email", std::string());
  token_ = saved.value("token", std::string());
}

bool AccountStore::SignedIn() const { return !Token().empty(); }

std::string AccountStore::Token() const {
  std::lock_guard<std::mutex> lock(mutex_);
  return token_;
}

std::string AccountStore::Email() const {
  std::lock_guard<std::mutex> lock(mutex_);
  return email_;
}

bool AccountStore::Save(const std::string& email, const std::string& token) {
  std::lock_guard<std::mutex> lock(mutex_);
  email_ = email;
  token_ = token;
  return WriteJsonFile(path_, {{"email", email_}, {"token", token_}});
}

bool AccountStore::Forget() {
  std::lock_guard<std::mutex> lock(mutex_);
  const bool had = !token_.empty();
  email_.clear();
  token_.clear();
  WriteJsonFile(path_, Json::object());
  return had;
}

Json AccountStore::Summary() const {
  std::lock_guard<std::mutex> lock(mutex_);
  Json summary = {{"signed_in", !token_.empty()}, {"email", email_}};
  const long long expires = TokenExpiry(token_);
  summary["expires"] = expires > 0 ? Json(expires) : Json(nullptr);
  return summary;
}

}  // namespace defyx_cli
