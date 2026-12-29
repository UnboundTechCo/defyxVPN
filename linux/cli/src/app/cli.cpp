#include "app/cli.h"

#include <chrono>
#include <cstdlib>
#include <iostream>
#include <thread>

#include "app/args.h"
#include "app/printer.h"
#include "app/requests.h"
#include "app/usage.h"
#include "common/paths.h"
#include "daemon/daemon.h"
#include "ipc/control_socket.h"

#ifndef DEFYX_CLI_VERSION
#define DEFYX_CLI_VERSION "dev"
#endif

namespace defyx_cli {
namespace {

constexpr int kExitFailed = 1;
constexpr int kExitUsage = 2;
constexpr int kExitNoDaemon = 3;
constexpr int kDefaultWaitSeconds = 120;

DaemonOptions DaemonOptionsOf(const Args& args) {
  DaemonOptions options;
  options.core = args.Value("core");
  options.socket = args.Value("socket");
  options.group = args.Value("group");
  options.connect = args.Has("connect");
  options.verbose = args.Has("verbose");
  return options;
}

// Asks for the status until the connection is up (0) or has failed or ended
// (1), or the time is up (1).
int WaitConnected(const std::string& socket, int seconds) {
  const auto deadline =
      std::chrono::steady_clock::now() + std::chrono::seconds(seconds);
  while (std::chrono::steady_clock::now() < deadline) {
    Json reply;
    std::string error;
    if (!SendRequest(socket, {{"cmd", "status"}}, reply, error)) {
      std::cerr << "defyx: " << error << "\n";
      return kExitNoDaemon;
    }
    const Json status = reply.value("status", Json::object());
    const std::string state = TextOf(status, "state");
    if (state == "connected") return 0;
    if (state != "connecting") {
      std::cerr << "defyx: not connected: " << TextOf(status, "error")
                << "\n";
      return kExitFailed;
    }
    std::this_thread::sleep_for(std::chrono::milliseconds(500));
  }
  std::cerr << "defyx: still connecting after " << seconds << "s\n";
  return kExitFailed;
}

int Send(const Args& args) {
  Json request;
  std::string error;
  if (!BuildRequest(args, request, error)) {
    std::cerr << "defyx: " << error << "\n";
    return kExitUsage;
  }
  const std::string socket =
      args.Has("socket") ? args.Value("socket") : ClientSocket();
  Json reply;
  if (!SendRequest(socket, request, reply, error)) {
    std::cerr << "defyx: " << error << "\n";
    return kExitNoDaemon;
  }
  if (args.Has("json")) {
    std::cout << reply.dump(2, ' ', false, Json::error_handler_t::replace)
              << "\n";
  } else {
    PrintReply(TextOf(request, "cmd"), reply, std::cout, std::cerr);
  }
  if (!reply.value("ok", false)) return kExitFailed;
  if (args.command == "connect" && args.Has("wait")) {
    const int seconds = std::atoi(args.Value("timeout").c_str());
    return WaitConnected(socket, seconds > 0 ? seconds : kDefaultWaitSeconds);
  }
  return 0;
}

}  // namespace

int RunCli(int argc, const char* const* argv) {
  Args args;
  std::string error;
  if (!ParseArgs(argc, argv, args, error)) {
    std::cerr << "defyx: " << error << "\n";
    return kExitUsage;
  }
  if (args.command.empty() || args.command == "help" || args.Has("help")) {
    PrintUsage(std::cout);
    return args.command.empty() ? kExitUsage : 0;
  }
  if (args.command == "version") {
    std::cout << "defyx " << DEFYX_CLI_VERSION << "\n";
    return 0;
  }
  if (args.command == "daemon") return RunDaemon(DaemonOptionsOf(args));
  return Send(args);
}

}  // namespace defyx_cli
