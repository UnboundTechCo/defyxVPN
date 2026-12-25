// Temporary: has the exports the bridge needs, and eight threads that report.
#include <windows.h>

#include <atomic>
#include <thread>

typedef void(__stdcall* Listener)(const char*);
static std::atomic<Listener> listener{nullptr};

extern "C" __declspec(dllexport) void WinSetProgressListener(Listener value) {
  if (listener.exchange(value) != nullptr) return;
  for (int i = 0; i < 8; ++i) {
    std::thread([] { for (;;) listener.load()("Data: x"); }).detach();
  }
}

#define STUB(name) extern "C" __declspec(dllexport) long long name() { return 0; }
STUB(WinStop) STUB(WinMeasurePing) STUB(WinGetFlag) STUB(WinStartVPN)
STUB(WinStopVPN) STUB(WinSetAsnName) STUB(WinSetTimeZone) STUB(WinGetFlowLine)
STUB(WinGetCachedFlowLine) STUB(WinDecodeAndVerifyFlowline) STUB(WinSetCacheDir)
STUB(WinFreeString) STUB(WinSetSystemProxy) STUB(WinResetSystemProxy)
STUB(WinLogin) STUB(WinLoginByCode)
