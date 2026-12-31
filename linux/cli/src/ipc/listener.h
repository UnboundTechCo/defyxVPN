#pragma once

#include <atomic>
#include <condition_variable>
#include <functional>
#include <mutex>
#include <string>
#include <thread>

namespace defyx_cli {

// Accepts the connections of a listening socket, each handled on a thread of
// its own, so a slow sign-in never holds up a status.
class Listener {
 public:
  Listener() = default;
  ~Listener();

  Listener(const Listener&) = delete;
  Listener& operator=(const Listener&) = delete;

  // Takes the listening socket fd; handle gets each connection and closes it.
  void Start(int fd, std::function<void(int client)> handle);
  // Stops accepting, closes the socket and waits for the connections still
  // being handled.
  void Stop();

 private:
  void Accept();

  int fd_ = -1;
  std::function<void(int)> handle_;
  std::atomic<bool> running_{false};
  std::thread thread_;
  std::mutex mutex_;
  std::condition_variable idle_;
  int active_ = 0;
};

// Sends all of data; false when the peer is gone.
bool SendAll(int fd, const std::string& data);

// Waits up to seconds for fd to be ready to read. False on a timeout.
bool WaitReadable(int fd, int seconds);

}  // namespace defyx_cli
