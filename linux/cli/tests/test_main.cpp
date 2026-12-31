#include <unistd.h>

#include <cstdlib>
#include <filesystem>
#include <iostream>

#include "common/log.h"
#include "test.h"

namespace defyx_test {
namespace {

int g_failures = 0;
const char* g_current = "";

}  // namespace

std::vector<TestCase>& Registry() {
  static std::vector<TestCase> tests;
  return tests;
}

void Fail(const char* file, int line, const std::string& what) {
  ++g_failures;
  std::cerr << "FAIL " << g_current << " (" << file << ":" << line
            << "): " << what << "\n";
}

std::string TempDir() {
  std::string pattern =
      (std::filesystem::temp_directory_path() / "defyx-test-XXXXXX").string();
  const char* made = mkdtemp(pattern.data());
  if (!made) std::abort();
  return made;
}

}  // namespace defyx_test

int main() {
  defyx_cli::SetLogQuiet(true);
  for (const auto& test : defyx_test::Registry()) {
    defyx_test::g_current = test.name;
    test.run();
  }
  std::cout << defyx_test::Registry().size() << " tests, "
            << defyx_test::g_failures << " failures\n";
  return defyx_test::g_failures == 0 ? 0 : 1;
}
