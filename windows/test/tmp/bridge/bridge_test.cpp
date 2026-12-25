// Temporary: see CMakeLists.txt.
#include <atomic>
#include <chrono>
#include <cstdio>
#include <string>
#include <thread>

#include "dxcore_bridge.h"

static bool IsFolder(const wchar_t* path) {
  const DWORD attributes = GetFileAttributesW(path);
  return attributes != INVALID_FILE_ATTRIBUTES && (attributes & FILE_ATTRIBUTE_DIRECTORY);
}

int main() {
  setvbuf(stdout, nullptr, _IONBF, 0);
  DXCoreBridge& bridge = *new DXCoreBridge();
  if (!bridge.Load()) { puts("FAIL  the core loads"); return 1; }

  int late = 0;
  long long total = 0;
  double slowest = 0;
  const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(20);
  int rounds = 0;
  for (; std::chrono::steady_clock::now() < end; ++rounds) {
    std::atomic<int> calls{0};
    std::atomic<int> after{0};
    std::atomic<bool> off{false};
    bridge.SetProgressCallback([&](const std::string&) { ++calls; if (off) ++after; });
    while (calls < 20) std::this_thread::yield();
    const auto start = std::chrono::steady_clock::now();
    bridge.SetProgressCallback(nullptr);
    off = true;
    const std::chrono::duration<double, std::milli> took = std::chrono::steady_clock::now() - start;
    if (took.count() > slowest) slowest = took.count();
    std::this_thread::sleep_for(std::chrono::microseconds(200));
    late += after;
    total += calls;
  }
  printf("%s  no report after the callback was taken off (%d times, %lld reports, %d late, slowest %.1f ms)\n",
         late == 0 ? "PASS" : "FAIL", rounds, total, late, slowest);

  bridge.SetCacheDir("bridge-test\\\xD0\x98\xD0\xB2\xD0\xB0\xD0\xBD\\defyx");
  const bool created = IsFolder(L"bridge-test\\\x0418\x0432\x0430\x043D\\defyx");
  printf("%s  a cache folder named in Cyrillic is created\n", created ? "PASS" : "FAIL");
  bridge.SetCacheDir("?:\\no\\such\\drive");
  bridge.SetCacheDir("");
  puts("PASS  a cache folder that can't be created doesn't end the app");
  bridge.SetCacheDir("bad \xFF\xFE bytes\\defyx");
  puts("PASS  nor does one that isn't valid UTF-8");
  return late == 0 && created ? 0 : 1;
}
