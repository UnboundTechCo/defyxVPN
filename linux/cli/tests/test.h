#pragma once

// A small test harness, so the CLI's tests need nothing beyond the compiler.

#include <functional>
#include <sstream>
#include <string>
#include <vector>

namespace defyx_test {

struct TestCase {
  const char* name;
  std::function<void()> run;
};

std::vector<TestCase>& Registry();

struct Registrar {
  Registrar(const char* name, std::function<void()> run) {
    Registry().push_back({name, std::move(run)});
  }
};

void Fail(const char* file, int line, const std::string& what);

// A fresh, empty folder for one test's files.
std::string TempDir();

}  // namespace defyx_test

#define TEST(name)                                                  \
  static void name();                                               \
  static defyx_test::Registrar name##_registrar(#name, name);       \
  static void name()

#define EXPECT(condition)                                           \
  do {                                                              \
    if (!(condition)) defyx_test::Fail(__FILE__, __LINE__, #condition); \
  } while (0)

#define EXPECT_EQ(actual, expected)                                 \
  do {                                                              \
    /* Copies: a reference could outlive a temporary it points in. */ \
    const auto actual_value = (actual);                             \
    const auto expected_value = (expected);                         \
    if (!(actual_value == expected_value)) {                        \
      std::ostringstream message;                                   \
      message << #actual << " is " << actual_value << ", expected " \
              << expected_value;                                    \
      defyx_test::Fail(__FILE__, __LINE__, message.str());          \
    }                                                               \
  } while (0)
