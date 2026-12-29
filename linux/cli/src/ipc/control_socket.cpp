#include "ipc/control_socket.h"

#include <grp.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <unistd.h>

#include <cerrno>
#include <cstring>

namespace defyx_cli {
namespace {

constexpr size_t kMaxRequest = 64 * 1024;
constexpr size_t kMaxReply = 4 * 1024 * 1024;
// A request must arrive at once; a reply can take as long as a sign-in.
constexpr int kRequestSeconds = 10;
constexpr int kReplySeconds = 180;

// The socket address of path. False when the path is too long for one.
bool UnixAddress(const std::string& path, sockaddr_un& address) {
  address = sockaddr_un{};
  if (path.size() >= sizeof(address.sun_path)) {
    errno = ENAMETOOLONG;
    return false;
  }
  address.sun_family = AF_UNIX;
  std::strncpy(address.sun_path, path.c_str(), sizeof(address.sun_path) - 1);
  return true;
}

int ConnectTo(const std::string& path) {
  sockaddr_un address;
  if (!UnixAddress(path, address)) return -1;
  const int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  if (fd < 0) return -1;
  if (connect(fd, reinterpret_cast<sockaddr*>(&address), sizeof(address))) {
    const int error = errno;
    close(fd);
    errno = error;
    return -1;
  }
  return fd;
}

// Reads up to the first newline. False on a timeout, a closed connection or
// a line longer than limit.
bool ReadLine(int fd, std::string& line, size_t limit, int seconds) {
  line.clear();
  char buffer[4096];
  while (line.find('\n') == std::string::npos) {
    if (line.size() > limit || !WaitReadable(fd, seconds)) return false;
    const ssize_t n = recv(fd, buffer, sizeof(buffer), 0);
    if (n < 0 && errno == EINTR) continue;
    if (n <= 0) return false;
    line.append(buffer, static_cast<size_t>(n));
  }
  line.resize(line.find('\n'));
  return true;
}

}  // namespace

ControlServer::ControlServer(Service& service) : service_(service) {}

ControlServer::~ControlServer() { Stop(); }

std::string ControlServer::Listen(const std::string& path,
                                  const std::string& group) {
  gid_t gid = 0;
  if (!group.empty()) {
    const struct group* found = getgrnam(group.c_str());
    if (!found) return "no group is called " + group;
    gid = found->gr_gid;
  }
  const int running = ConnectTo(path);
  if (running >= 0) {
    close(running);
    return "a daemon already listens at " + path;
  }
  sockaddr_un address;
  if (!UnixAddress(path, address)) return "the socket path is too long";
  unlink(path.c_str());
  const int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  // Others can't write to the socket even before the chmod, so none can
  // connect in between.
  if (fd < 0 ||
      bind(fd, reinterpret_cast<sockaddr*>(&address), sizeof(address)) != 0 ||
      chmod(path.c_str(), group.empty() ? 0600 : 0660) != 0 ||
      (!group.empty() && chown(path.c_str(), static_cast<uid_t>(-1), gid)) ||
      listen(fd, 16) != 0) {
    const std::string reason = std::strerror(errno);
    if (fd >= 0) close(fd);
    return "could not listen at " + path + ": " + reason;
  }
  path_ = path;
  listener_.Start(fd, [this](int client) { Serve(client); });
  return {};
}

void ControlServer::Stop() {
  listener_.Stop();
  if (!path_.empty()) unlink(path_.c_str());
  path_.clear();
}

void ControlServer::Serve(int client) {
  std::string line;
  if (!ReadLine(client, line, kMaxRequest, kRequestSeconds)) return;
  const Json request = Json::parse(line, nullptr, false);
  const Json reply = request.is_discarded()
                         ? Fail("the request is not JSON")
                         : service_.Handle(request);
  SendAll(client, JsonLine(reply) + "\n");
}

bool SendRequest(const std::string& path, const Json& request, Json& reply,
                 std::string& error) {
  const int fd = ConnectTo(path);
  if (fd < 0) {
    error = errno == EACCES
                ? "no permission to use " + path +
                      " (use sudo, or join the daemon's group)"
                : "no Defyx daemon answers at " + path +
                      " (start one with: defyx daemon)";
    return false;
  }
  std::string line;
  const bool answered = SendAll(fd, JsonLine(request) + "\n") &&
                        ReadLine(fd, line, kMaxReply, kReplySeconds);
  close(fd);
  reply = answered ? Json::parse(line, nullptr, false) : Json();
  if (!reply.is_object()) {
    error = "the daemon gave no answer";
    return false;
  }
  return true;
}

}  // namespace defyx_cli
