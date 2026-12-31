#include "daemon/daemon.h"

#include <fcntl.h>
#include <signal.h>
#include <sys/stat.h>
#include <unistd.h>

#include <ctime>

#include "common/files.h"
#include "common/log.h"
#include "common/paths.h"
#include "core/dx_core.h"
#include "daemon/premium.h"
#include "daemon/service.h"
#include "engine/engine.h"
#include "ipc/control_socket.h"

namespace defyx_cli {
namespace {

std::string ParentOf(const std::string& path) {
  const size_t slash = path.find_last_of('/');
  return slash == std::string::npos ? "." : path.substr(0, slash);
}

// Creates the folders. The system socket's folder is open to all: the
// socket's own mode decides who may use it.
bool PrepareDirs(const Paths& paths) {
  const std::string socket_dir = ParentOf(paths.socket);
  if (!EnsureDir(paths.state_dir) || !EnsureDir(paths.cache_dir) ||
      !EnsureDir(socket_dir)) {
    return false;
  }
  if (geteuid() == 0 && socket_dir == ParentOf(SystemPaths().socket)) {
    chmod(socket_dir.c_str(), 0755);
  }
  return true;
}

// The core's engines print each connection they carry, with its host, to
// stdout and stderr. Unless verbose, that goes nowhere, so the journal keeps
// no one's browsing: only the daemon's own lines are logged.
void SilenceTheCore(bool verbose) {
  if (verbose) return;
  const int log_fd = dup(STDERR_FILENO);
  const int null_fd = open("/dev/null", O_WRONLY);
  if (log_fd < 0 || null_fd < 0) {
    if (log_fd >= 0) close(log_fd);
    if (null_fd >= 0) close(null_fd);
    return;
  }
  SetLogFd(log_fd);
  dup2(null_fd, STDOUT_FILENO);
  dup2(null_fd, STDERR_FILENO);
  close(null_fd);
}

// The signals that stop the daemon, blocked in every thread (the core's too,
// as they start later) so that only sigwait gets them.
sigset_t BlockStopSignals() {
  sigset_t signals;
  sigemptyset(&signals);
  sigaddset(&signals, SIGINT);
  sigaddset(&signals, SIGTERM);
  sigaddset(&signals, SIGHUP);
  pthread_sigmask(SIG_BLOCK, &signals, nullptr);
  signal(SIGPIPE, SIG_IGN);
  return signals;
}

}  // namespace

int RunDaemon(const DaemonOptions& options) {
  sigset_t signals = BlockStopSignals();
  Paths paths = DaemonPaths();
  if (!options.socket.empty()) paths.socket = options.socket;
  if (!options.group.empty() && geteuid() != 0) {
    Log("--group needs the daemon to run as root");
    return 2;
  }
  if (!PrepareDirs(paths)) {
    Log("could not create " + paths.state_dir + " or " + paths.cache_dir);
    return 1;
  }
  SilenceTheCore(options.verbose);
  if (!DxCore::Load(options.core)) {
    Log("could not load the Defyx core (libdxcore_amd64.so): put it next to "
        "defyx, in /usr/lib/defyx, or name it with --core");
    return 1;
  }

  DxCore core;
  SettingsStore settings(paths.state_dir + "/settings.json");
  AccountStore account(paths.state_dir + "/account.json");
  FlowLineStore flow_line(paths.state_dir + "/flowline.json");
  Engine engine(core, settings, account, flow_line,
                {paths.cache_dir, geteuid() == 0,
                 []() { return static_cast<long long>(std::time(nullptr)); }});
  Premium premium(core, account, engine);
  Service service(engine, settings, premium);
  ControlServer control(service);

  const std::string error = control.Listen(paths.socket, options.group);
  if (!error.empty()) {
    Log(error);
    return 1;
  }
  engine.Start(options.verbose);
  Log("ready; control socket " + paths.socket + ", files in " +
      paths.state_dir);

  if (options.connect || settings.Get().auto_connect) {
    const std::string connect_error = engine.Connect();
    if (!connect_error.empty()) Log(connect_error);
  }

  int received = 0;
  sigwait(&signals, &received);
  Log("stopping");
  control.Stop();
  engine.Shutdown();
  return 0;
}

}  // namespace defyx_cli
