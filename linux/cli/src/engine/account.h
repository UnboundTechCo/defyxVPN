#pragma once

#include <mutex>
#include <string>

#include "common/json.h"

namespace defyx_cli {

// What a premium sign-in gave: a token, or the reason it was refused.
struct LoginResult {
  std::string token;
  std::string error;
};

// The core's answer to a sign-in, as the app reads it (coreLoginTokens): a
// bare token from older cores, else JSON with access_token or error.
LoginResult ParseLoginAnswer(const std::string& answer);

// This device for the premium API, as the Linux app describes it: its
// machine id, OS and name. Asks for one long-lived token, as the CLI has no
// way to refresh a short one.
std::string DeviceJson();

// When the token runs out, by its exp claim, in seconds since 1970; 0 when it
// doesn't say.
long long TokenExpiry(const std::string& token);

// The premium sign-in, kept in a file only its owner can read. Safe to use
// from any thread; the token is never logged.
class AccountStore {
 public:
  explicit AccountStore(std::string path);

  bool SignedIn() const;
  std::string Token() const;
  // The email signed in with; empty for an access code.
  std::string Email() const;

  bool Save(const std::string& email, const std::string& token);
  // Forgets the sign-in. True when there was one.
  bool Forget();

  // {"signed_in", "email", "expires"} without the token.
  Json Summary() const;

 private:
  const std::string path_;
  mutable std::mutex mutex_;
  std::string email_;
  std::string token_;
};

}  // namespace defyx_cli
