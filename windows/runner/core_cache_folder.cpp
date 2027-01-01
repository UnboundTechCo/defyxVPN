#include "core_cache_folder.h"

#include <system_error>
#include <vector>

namespace {

constexpr char kLastFlowline[] = "flowline_cache.dfx";

}  // namespace

void ClearCoreCacheFolder(const std::filesystem::path& folder) {
  namespace fs = std::filesystem;
  std::error_code error;

  std::vector<fs::path> old;
  for (fs::directory_iterator entry(folder, error), end;
       !error && entry != end; entry.increment(error)) {
    if (entry->path().filename() != kLastFlowline) old.push_back(entry->path());
  }
  for (const fs::path& path : old) {
    // Windows doesn't delete read-only files. What is in use stays.
    fs::permissions(path, fs::perms::owner_write, fs::perm_options::add, error);
    fs::remove_all(path, error);
  }

  fs::create_directories(folder, error);
}
