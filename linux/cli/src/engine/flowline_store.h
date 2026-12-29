#pragma once

#include <mutex>
#include <string>

#include "common/json.h"

namespace defyx_cli {

// The method list of the last FlowLine fetched, kept in a file: the Linux
// core keeps no copy the CLI can read back, and a connect must work without
// reaching the FlowLine servers first.
class FlowLineStore {
 public:
  explicit FlowLineStore(std::string path);

  // Keeps the methods of a FlowLine the core fetched. False when it holds no
  // method list, which leaves the kept one as it was.
  bool Keep(const std::string& flow_line, long long now);

  // The kept method list; an empty array when there is none.
  Json Methods() const;

  // When the kept list was fetched, in seconds since 1970; 0 when never.
  long long FetchedAt() const;

  // Drops the methods of an account, after signing out.
  void DropAccountMethods();

 private:
  void Save();

  const std::string path_;
  mutable std::mutex mutex_;
  Json methods_;
  long long fetched_at_ = 0;
};

}  // namespace defyx_cli
