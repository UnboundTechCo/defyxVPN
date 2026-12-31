#pragma once

#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <windows.h>

#include "core_moves.h"

class DXCoreBridge {
 public:
  // Loads DXcore.dll for as long as the process runs. It is a Go library, and
  // Go can't be unloaded: its threads go on, in code that is no longer there.
  bool Load();

  // Register progress callback; will be called from DXcore threads. nullptr
  // ends that: once this returns, the callback isn't running and never will.
  void SetProgressCallback(std::function<void(const std::string&)> cb);

  // Wrapper APIs
  int Stop();
  int MeasurePing();
  std::string GetFlag();
  // The core's security report as JSON; empty when the DLL is too old.
  std::string GetSecurityReport();
  void StartVPN(const std::string& cache_dir, const std::string& flow_line,
                const std::string& pattern, const bool deepScan);
  int StopVPN();
  // Starts one of the user's moves (CoreMoves); true when the core started it.
  bool Move(const std::string& method) const;
  // Tells the core the device moved to another network: "wifi", "cellular",
  // "ethernet", or "none" without a network. A DLL too old to be told learns
  // of it at the next connect.
  void NetworkChanged(const std::string& link) const {
    if (lib_ && pNetworkChanged_) pNetworkChanged_(link.c_str());
  }
  // The user's Like or Dislike of the connection in use; true when the core
  // took it. A DLL too old for ratings takes none.
  bool RateConnection(bool good) const {
    return lib_ && pRateConnection_ && pRateConnection_(good ? 1 : 0) != 0;
  }
  // How much went through since the core started, as JSON; empty when the DLL
  // is too old to count.
  std::string GetDataUse() const {
    return lib_ && pDataUse_ ? Take(pDataUse_()) : std::string();
  }
  int StartTunnel();
  void SetSplitTunnel(const std::string& mode, const std::string& rules,
                      const std::string& apps);
  void StopTunnel();
  // Resolver of the connected step, for the tunnel process; empty when the
  // DLL is too old to say.
  std::string GetTunnelDNS();
  void SetTunnelDNS(const std::string& address);
  void SetAsnName();
  int SetTimeZone(float tz);
  std::string GetFlowLine(bool is_test, const std::string& token);
  std::string GetCachedFlowLine();
  std::string DecodeAndVerifyFlowline(const std::string& flow_line);
  void SetCacheDir(const std::string& cache_dir);
  void SetConnectionMethod(const std::string& method);
  int SetSystemProxy();
  int ResetSystemProxy();
  std::string Login(const std::string& email, const std::string& password, const std::string& device);
  std::string LoginByCode(const std::string& code, const std::string& device);

  // Verifies the loaded DXcore.dll when a gateway key is configured.
  // Returns true if verification is disabled or the HMAC handshake succeeds.
  bool PerformGatewayHandshake();

  bool IsLoaded() const { return lib_ != nullptr; }

 private:
  HMODULE lib_ = nullptr;

  using progress_cb_t = void (*)(const char*);
  using WinSetProgressListener_t = void (*)(progress_cb_t);
  using WinStop_t = int (*)();
  using WinMeasurePing_t = int (*)();
  using WinGetFlag_t = const char* (*)();
  using WinSecurityReport_t = const char* (*)();
  using WinStartVPN_t = void (*)(const char*, const char*, const char*, int, int);
  using WinStopVPN_t = int (*)();
  using WinNetworkChanged_t = void (*)(const char*);
  using WinRateConnection_t = int (*)(int);
  using WinDataUse_t = const char* (*)();
  using WinStartTunnel_t = int (*)();
  using WinSetSplitTunnel_t = void (*)(const char*, const char*, const char*);
  using WinStopTunnel_t = void (*)();
  using WinGetTunnelDNS_t = const char* (*)();
  using WinSetTunnelDNS_t = void (*)(const char*);
  using WinSetAsnName_t = void (*)();
  using WinSetTimeZone_t = int (*)(float);
  using WinGetFlowLine_t = const char* (*)(int, const char*);
  using WinGetCachedFlowLine_t = const char* (*)();
  using WinDecodeAndVerifyFlowline_t = const char* (*)(const char*);
  using WinSetCacheDir_t = void (*)(const char*);
  // using WinSetConnectionMethod_t = void (*)(const char*);
  using WinFreeString_t = void (*)(char*);
  using WinSetSystemProxy_t = int (*)();
  using WinResetSystemProxy_t = int (*)();
  using WinRequestHandshake_t = char* (*)(char*, char*);
  using WinCompleteHandshake_t = char* (*)(char*);
  using WinLogin_t = const char* (*)(const char*, const char*, const char*);
  using WinLoginByCode_t = const char* (*)(const char*, const char*);

  WinSetProgressListener_t pSetProgress_ = nullptr;
  WinStop_t pStop_ = nullptr;
  WinMeasurePing_t pMeasurePing_ = nullptr;
  WinGetFlag_t pGetFlag_ = nullptr;
  WinSecurityReport_t pSecurityReport_ = nullptr;
  WinStartVPN_t pStartVPN_ = nullptr;
  WinStopVPN_t pStopVPN_ = nullptr;
  CoreMoves moves_;
  WinNetworkChanged_t pNetworkChanged_ = nullptr;
  WinRateConnection_t pRateConnection_ = nullptr;
  WinDataUse_t pDataUse_ = nullptr;
  WinStartTunnel_t pStartTunnel_ = nullptr;
  WinSetSplitTunnel_t pSetSplitTunnel_ = nullptr;
  WinStopTunnel_t pStopTunnel_ = nullptr;
  WinGetTunnelDNS_t pGetTunnelDNS_ = nullptr;
  WinSetTunnelDNS_t pSetTunnelDNS_ = nullptr;
  WinSetAsnName_t pSetAsnName_ = nullptr;
  WinSetTimeZone_t pSetTimeZone_ = nullptr;
  WinGetFlowLine_t pGetFlowLine_ = nullptr;
  WinGetCachedFlowLine_t pGetCachedFlowLine_ = nullptr;
  WinDecodeAndVerifyFlowline_t pDecodeAndVerifyFlowline_ = nullptr;
  WinSetCacheDir_t pSetCacheDir_ = nullptr;
  // WinSetConnectionMethod_t pSetConnectionMethod_ = nullptr;
  WinFreeString_t pFreeString_ = nullptr;
  WinSetSystemProxy_t pSetSystemProxy_ = nullptr;
  WinResetSystemProxy_t pResetSystemProxy_ = nullptr;
  WinRequestHandshake_t pRequestHandshake_ = nullptr;
  WinCompleteHandshake_t pCompleteHandshake_ = nullptr;
  WinLogin_t pLogin_ = nullptr;
  WinLoginByCode_t pLoginByCode_ = nullptr;
  // Copies a string the DLL returned and hands it back to be freed.
  std::string Take(const char* s) const;
  static void __stdcall ProgressTrampoline(const char* msg);
  static DXCoreBridge* s_instance_;
  std::mutex progress_mutex_;
  std::function<void(const std::string&)> progress_cb_;
};
