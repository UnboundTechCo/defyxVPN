// Temporary: what happens to a process once the core is unloaded, as the app
// did on its way out. There it had about a millisecond left to live, here three
// seconds.
#include <windows.h>

#include <cstdio>

int wmain(int argc, wchar_t** argv) {
  HMODULE core = LoadLibraryExW(argv[1], nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
  if (core == nullptr) {
    printf("The core didn't load: %lu\n", GetLastError());
    return 2;
  }
  Sleep(500);
  if (argc > 2) FreeLibrary(core);
  printf("%s: ", argc > 2 ? "unloaded" : "kept loaded");
  fflush(stdout);
  Sleep(3000);
  puts("alive after 3 s");
  return 0;
}
