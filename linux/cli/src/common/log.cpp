#include "common/log.h"

#include <unistd.h>

#include <atomic>
#include <mutex>

namespace defyx_cli {
namespace {

std::mutex g_log_mutex;
std::atomic<bool> g_quiet{false};
std::atomic<int> g_fd{STDERR_FILENO};

}  // namespace

void Log(const std::string& message) {
  if (g_quiet) return;
  const std::string line = "defyx: " + message + "\n";
  std::lock_guard<std::mutex> lock(g_log_mutex);
  size_t written = 0;
  while (written < line.size()) {
    const ssize_t n =
        write(g_fd, line.data() + written, line.size() - written);
    if (n <= 0) return;
    written += static_cast<size_t>(n);
  }
}

void SetLogFd(int fd) { g_fd = fd; }

void SetLogQuiet(bool quiet) { g_quiet = quiet; }

}  // namespace defyx_cli
