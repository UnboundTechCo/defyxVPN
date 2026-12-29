#include "ipc/listener.h"

#include <poll.h>
#include <sys/socket.h>
#include <unistd.h>

#include <cerrno>
#include <string>

namespace defyx_cli {
namespace {

// How often the accept loop looks whether it should stop.
constexpr int kStopCheckMs = 200;

}  // namespace

Listener::~Listener() { Stop(); }

void Listener::Start(int fd, std::function<void(int client)> handle) {
  Stop();
  fd_ = fd;
  handle_ = std::move(handle);
  running_ = true;
  thread_ = std::thread([this]() { Accept(); });
}

void Listener::Stop() {
  if (!running_.exchange(false)) return;
  thread_.join();
  close(fd_);
  fd_ = -1;
  std::unique_lock<std::mutex> lock(mutex_);
  idle_.wait(lock, [this]() { return active_ == 0; });
}

void Listener::Accept() {
  while (running_) {
    pollfd ready = {fd_, POLLIN, 0};
    if (poll(&ready, 1, kStopCheckMs) <= 0) continue;
    const int client = accept(fd_, nullptr, nullptr);
    if (client < 0) continue;
    {
      std::lock_guard<std::mutex> lock(mutex_);
      ++active_;
    }
    std::thread([this, client]() {
      handle_(client);
      close(client);
      std::lock_guard<std::mutex> lock(mutex_);
      if (--active_ == 0) idle_.notify_all();
    }).detach();
  }
}

bool SendAll(int fd, const std::string& data) {
  size_t sent = 0;
  while (sent < data.size()) {
    const ssize_t n = send(fd, data.data() + sent, data.size() - sent, 0);
    if (n < 0 && errno == EINTR) continue;
    if (n <= 0) return false;
    sent += static_cast<size_t>(n);
  }
  return true;
}

bool WaitReadable(int fd, int seconds) {
  pollfd ready = {fd, POLLIN, 0};
  int result = 0;
  do {
    result = poll(&ready, 1, seconds * 1000);
  } while (result < 0 && errno == EINTR);
  return result > 0;
}

}  // namespace defyx_cli
