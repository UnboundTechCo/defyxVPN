// Temporary. How long the app waits for the core's first call at its start.
#include <windows.h>
#include <stdio.h>
int main(int argc, char** argv) {
  LARGE_INTEGER f, a, b, c;
  QueryPerformanceFrequency(&f);
  QueryPerformanceCounter(&a);
  HMODULE core = LoadLibraryA(argv[1]);
  if (!core) return 9;
  QueryPerformanceCounter(&b);
  ((void (*)(char*))GetProcAddress(core, "WinFreeString"))(NULL);
  QueryPerformanceCounter(&c);
  printf("TIME load %.0f ms, first call %.1f ms, error mode after it 0x%x\n", (b.QuadPart - a.QuadPart) * 1000.0 / f.QuadPart, (c.QuadPart - b.QuadPart) * 1000.0 / f.QuadPart, GetErrorMode());
  fflush(stdout);
  TerminateProcess(GetCurrentProcess(), 0);
}
