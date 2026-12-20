#include "core_data_dir.h"

#include <filesystem>
#include <glib.h>

namespace {

constexpr const char *kOldDir = "/tmp/defyx";

void MoveOldFiles(const std::filesystem::path &dir) {
  std::error_code ec;
  if (!std::filesystem::is_directory(kOldDir, ec)) return;
  std::filesystem::copy(kOldDir, dir,
                        std::filesystem::copy_options::recursive |
                            std::filesystem::copy_options::skip_existing,
                        ec);
}

}  // namespace

std::string CoreDataDir() {
  const std::filesystem::path dir =
      std::filesystem::path(g_get_user_data_dir()) / "defyx";
  std::error_code ec;
  if (!std::filesystem::exists(dir, ec)) {
    std::filesystem::create_directories(dir, ec);
    MoveOldFiles(dir);
  }
  return dir.string();
}
