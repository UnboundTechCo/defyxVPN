// Temporary. watch <app.exe> <starts> <seconds>: starts the app as Explorer
// would, and says for each start whether Windows would record a crash at the
// end. Then crashes it once, in a thread of its own.
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
typedef LONG(NTAPI* query_fn)(HANDLE, int, void*, ULONG, ULONG*);
static query_fn query;
static HANDLE start(const char* app) {
  STARTUPINFOA startup = {sizeof(startup)};
  PROCESS_INFORMATION process;
  if (!CreateProcessA(app, NULL, NULL, NULL, FALSE, 0, NULL, NULL, &startup, &process)) exit(9);
  printf("pid 0x%lx: ", process.dwProcessId);
  return process.hProcess;
}
static ULONG watch(HANDLE process, ULONGLONG limit) {
  ULONGLONG begin = GetTickCount64();
  ULONG last = 0xffffffff, mode = 0;
  while (GetTickCount64() - begin < limit && WaitForSingleObject(process, 1) == WAIT_TIMEOUT) {
    if (query(process, 12, &mode, sizeof(mode), NULL) == 0 && mode != last) {
      printf("%llu ms 0x%lx, ", GetTickCount64() - begin, mode);
      last = mode;
    }
  }
  return last;
}
int main(int argc, char** argv) {
  int starts = atoi(argv[2]), ended = 0, recorded = 0;
  ULONGLONG limit = 1000ULL * atoi(argv[3]);
  DWORD code = 0;
  query = (query_fn)GetProcAddress(GetModuleHandleA("ntdll.dll"), "NtQueryInformationProcess");
  SetErrorMode(0);
  for (int i = 0; i <= starts; i++) {
    HANDLE process = start(argv[1]);
    ULONG mode = watch(process, limit);
    if (WaitForSingleObject(process, 0) == WAIT_OBJECT_0) {
      GetExitCodeProcess(process, &code);
      printf("ended by itself, exit code 0x%lx\n", code);
      ended++;
    } else if (i < starts) {
      printf("a crash would be recorded: %s\n", (mode & 2) ? "NO" : "yes");
      recorded += !(mode & 2);
      TerminateProcess(process, 0);
      WaitForSingleObject(process, 10000);
      Sleep(500);
    } else {
      printf("crashing it, ");
      fflush(stdout);
      CreateRemoteThread(process, NULL, 0, (LPTHREAD_START_ROUTINE)0x10000, NULL, 0, NULL);
      WaitForSingleObject(process, 20000);
      GetExitCodeProcess(process, &code);
      printf("exit code 0x%lx\n", code);
    }
    fflush(stdout);
  }
  printf("TOTAL %d of %d starts would record a crash, %d ended by themselves\n", recorded, starts, ended);
  return 0;
}
