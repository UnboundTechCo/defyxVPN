#include <sys/stat.h>

#include "ipc/control_socket.h"
#include "service_fixture.h"

using defyx_cli::Json;

TEST(TheSocketAnswersRequests) {
  defyx_test::ServiceFixture f;
  defyx_cli::ControlServer server(f.service);
  const std::string path = f.dir + "/d.sock";
  EXPECT_EQ(server.Listen(path, ""), std::string());
  struct stat info;
  EXPECT(stat(path.c_str(), &info) == 0 && (info.st_mode & 0777) == 0600);
  Json reply;
  std::string error;
  EXPECT(defyx_cli::SendRequest(path, {{"cmd", "status"}}, reply, error));
  EXPECT(reply["ok"].get<bool>());
  EXPECT(defyx_cli::SendRequest(path, {{"cmd", "nope"}}, reply, error));
  EXPECT(!reply["ok"].get<bool>());
}

TEST(OnlyOneDaemonListens) {
  defyx_test::ServiceFixture f;
  defyx_cli::ControlServer first(f.service);
  defyx_cli::ControlServer second(f.service);
  const std::string path = f.dir + "/d.sock";
  EXPECT_EQ(first.Listen(path, ""), std::string());
  EXPECT(second.Listen(path, "").find("already") != std::string::npos);
}

TEST(AStoppedDaemonLeavesNoSocket) {
  defyx_test::ServiceFixture f;
  const std::string path = f.dir + "/d.sock";
  {
    defyx_cli::ControlServer server(f.service);
    EXPECT_EQ(server.Listen(path, ""), std::string());
  }
  Json reply;
  std::string error;
  EXPECT(!defyx_cli::SendRequest(path, {{"cmd", "status"}}, reply, error));
  EXPECT(error.find("no Defyx daemon") != std::string::npos);
}
