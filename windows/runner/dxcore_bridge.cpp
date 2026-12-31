#include "dxcore_bridge.h"

#include <filesystem>

DXCoreBridge* DXCoreBridge::s_instance_ = nullptr;

static std::wstring GetExeDir() {
  wchar_t path[MAX_PATH] = {0};
  GetModuleFileNameW(nullptr, path, MAX_PATH);
  std::filesystem::path p(path);
  return p.parent_path().wstring();
}

bool DXCoreBridge::Load() {
  if (lib_) return true;

  std::wstring dir = GetExeDir();
  std::wstring dll_path = dir + L"\\DXcore.dll";
  lib_ = LoadLibraryW(dll_path.c_str());
  if (!lib_) {
    // Try alongside data/ or working dir fallbacks
    lib_ = LoadLibraryW(L"DXcore.dll");
  }
  if (!lib_) return false;

  auto load = [&](auto& fn, const char* name) {
    fn = reinterpret_cast<std::remove_reference_t<decltype(fn)>>(GetProcAddress(lib_, name));
    return fn != nullptr;
  };

  bool ok = true;
  ok &= load(pSetProgress_, "WinSetProgressListener");
  ok &= load(pStop_, "WinStop");
  ok &= load(pMeasurePing_, "WinMeasurePing");
  ok &= load(pGetFlag_, "WinGetFlag");
  ok &= load(pStartVPN_, "WinStartVPN");
  ok &= load(pStopVPN_, "WinStopVPN");
  ok &= load(pSetAsnName_, "WinSetAsnName");
  ok &= load(pSetTimeZone_, "WinSetTimeZone");
  ok &= load(pGetFlowLine_, "WinGetFlowLine");
  ok &= load(pGetCachedFlowLine_, "WinGetCachedFlowLine");
  ok &= load(pDecodeAndVerifyFlowline_, "WinDecodeAndVerifyFlowline");
  ok &= load(pSetCacheDir_, "WinSetCacheDir");
  ok &= load(pFreeString_, "WinFreeString");
  ok &= load(pSetSystemProxy_, "WinSetSystemProxy");
  ok &= load(pResetSystemProxy_, "WinResetSystemProxy");
  // Handshake functions are optional — don't fail Load() if absent
  load(pRequestHandshake_, "WinRequestHandshake");
  load(pCompleteHandshake_, "WinCompleteHandshake");
  load(pStartTunnel_, "WinStartTunnel");
  load(pSetSplitTunnel_, "WinSetSplitTunnel");
  load(pStopTunnel_, "WinStopTunnel");
  load(pGetTunnelDNS_, "WinGetTunnelDNS");
  load(pSetTunnelDNS_, "WinSetTunnelDNS");
  moves_.Load(lib_);
  load(pNetworkChanged_, "WinNetworkChanged");
  load(pRateConnection_, "WinRateConnection");
  load(pDataUse_, "WinDataUse");
  load(pSecurityReport_, "WinSecurityReport");
  ok &= load(pLogin_, "WinLogin");
  ok &= load(pLoginByCode_, "WinLoginByCode");

  if (!ok) {
    lib_ = nullptr;
    return false;
  }

  // As it starts, Go turns off Windows' recording of crashes for the whole
  // app. The first call into it returns once it has started.
  pFreeString_(nullptr);
  SetErrorMode(GetErrorMode() & ~SEM_NOGPFAULTERRORBOX);

  s_instance_ = this;
  return true;
}

void DXCoreBridge::SetProgressCallback(
    std::function<void(const std::string&)> cb) {
  const bool listening = cb != nullptr;
  {
    std::lock_guard<std::mutex> lock(progress_mutex_);
    progress_cb_ = std::move(cb);
  }
  if (listening && pSetProgress_) {
    pSetProgress_(&DXCoreBridge::ProgressTrampoline);
  }
}

void DXCoreBridge::ProgressTrampoline(const char* msg) {
  if (!s_instance_) return;
  std::lock_guard<std::mutex> lock(s_instance_->progress_mutex_);
  if (s_instance_->progress_cb_) {
    s_instance_->progress_cb_(msg ? std::string(msg) : std::string());
  }
}

int DXCoreBridge::Stop() { return pStop_ ? pStop_() : 0; }

int DXCoreBridge::MeasurePing() { return pMeasurePing_ ? pMeasurePing_() : 0; }

std::string DXCoreBridge::GetFlag() {
  return pGetFlag_ ? Take(pGetFlag_()) : std::string();
}

std::string DXCoreBridge::GetSecurityReport() {
  return pSecurityReport_ ? Take(pSecurityReport_()) : std::string();
}

std::string DXCoreBridge::Take(const char* s) const {
  std::string out = s ? std::string(s) : std::string();
  if (s && pFreeString_) pFreeString_(const_cast<char*>(s));
  return out;
}

void DXCoreBridge::StartVPN(const std::string& cache_dir,
                            const std::string& flow_line,
                            const std::string& pattern,
                            const bool deepScan) {
  // The last argument, healthCheck, is ignored by the core, which never
  // reconnects on its own.
  if (pStartVPN_) pStartVPN_(cache_dir.c_str(), flow_line.c_str(), pattern.c_str(), deepScan, false);
}

int DXCoreBridge::StopVPN() { return pStopVPN_ ? pStopVPN_() : 0; }

bool DXCoreBridge::Move(const std::string& method) const { return lib_ && moves_.Move(method); }

int DXCoreBridge::StartTunnel() { return pStartTunnel_ ? pStartTunnel_() : 0; }

void DXCoreBridge::SetSplitTunnel(const std::string& mode,
                                  const std::string& rules,
                                  const std::string& apps) {
  if (pSetSplitTunnel_) pSetSplitTunnel_(mode.c_str(), rules.c_str(), apps.c_str());
}

void DXCoreBridge::StopTunnel() {
  if (pStopTunnel_) pStopTunnel_();
}

std::string DXCoreBridge::GetTunnelDNS() {
  return pGetTunnelDNS_ ? Take(pGetTunnelDNS_()) : std::string();
}

void DXCoreBridge::SetTunnelDNS(const std::string& address) {
  if (pSetTunnelDNS_) pSetTunnelDNS_(address.c_str());
}

void DXCoreBridge::SetAsnName() {
  if (pSetAsnName_) pSetAsnName_();
}

int DXCoreBridge::SetTimeZone(float tz) {
  return pSetTimeZone_ ? pSetTimeZone_(tz) : 0;
}

std::string DXCoreBridge::GetFlowLine(bool is_test, const std::string& token) {
  return pGetFlowLine_ ? Take(pGetFlowLine_(is_test ? 1 : 0, token.c_str())) : std::string();
}

std::string DXCoreBridge::GetCachedFlowLine() {
  return pGetCachedFlowLine_ ? Take(pGetCachedFlowLine_()) : std::string();
}

std::string DXCoreBridge::DecodeAndVerifyFlowline(const std::string& flow_line) {
  return pDecodeAndVerifyFlowline_ ? Take(pDecodeAndVerifyFlowline_(flow_line.c_str())) : std::string();
}

void DXCoreBridge::SetCacheDir(const std::string& cache_dir) {
  // u8path: a plain string would be read in the PC's code page, which garbles a
  // Windows user folder that isn't in English letters. The error code: this
  // build has no C++ exceptions (_HAS_EXCEPTIONS=0), so without it a failure
  // here would end the app.
  std::error_code error;
  std::filesystem::create_directories(std::filesystem::u8path(cache_dir), error);

  if (pSetCacheDir_) pSetCacheDir_(cache_dir.c_str());
}

// void DXCoreBridge::SetConnectionMethod(const std::string& method) {
//   if (pSetConnectionMethod_) pSetConnectionMethod_(method.c_str());
// }

int DXCoreBridge::SetSystemProxy() {
  return pSetSystemProxy_ ? pSetSystemProxy_() : 0;
}

int DXCoreBridge::ResetSystemProxy() {
  return pResetSystemProxy_ ? pResetSystemProxy_() : 0;
}

std::string DXCoreBridge::Login(const std::string& email, const std::string& password, const std::string& device) {
  return pLogin_ ? Take(pLogin_(email.c_str(), password.c_str(), device.c_str())) : std::string();
}

std::string DXCoreBridge::LoginByCode(const std::string& code, const std::string& device) {
  return pLoginByCode_ ? Take(pLoginByCode_(code.c_str(), device.c_str())) : std::string();
}


