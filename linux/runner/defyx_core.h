#pragma once

#include <string>
#include <functional>

namespace defyx_core {
// Simple logger to help with debugging native code. Writes to a log file next
// to the executable.
void LogMessage(const std::string& msg);

bool StartVPN(const std::string& cacheDir, const std::string& flowLine, const std::string& pattern, bool deepScan = false);
bool StopVPN();
// The user's moves through the core's steps and configs (core_moves.cpp):
// whether method names one, and starting it; true when the core started it.
bool IsMove(const std::string& method);
bool Move(const std::string& method);
// Tells the core the device moved to another network (core_notes.cpp):
// "wifi", "cellular", "ethernet", or "none" without a network.
void NetworkChanged(const std::string& link);
// The user's Like or Dislike of the connection in use (core_notes.cpp); true
// when the core took it.
bool RateConnection(bool good);
// How much went through since the core started, as JSON (core_notes.cpp);
// empty when the library is too old to count.
std::string GetDataUse();
void StartTun2Socks(long long fd, const std::string& addr);
void StopTun2Socks();

bool StartTunnel();
void SetSplitTunnel(const std::string& mode, const std::string& rules, const std::string& apps);
void StopTunnel();
// Resolver of the connected step, for the tunnel process; empty when the
// library is too old to say.
std::string GetTunnelDNS();
void SetTunnelDNS(const std::string& address);
void Stop();
long long MeasurePing();
std::string GetFlag();
// The core's security report as JSON; empty when the library is too old.
std::string GetSecurityReport();
void SetAsnName();
void SetTimeZone(float tz);
std::string GetFlowLine(bool isTest = false, const std::string& token = "");
std::string GetCachedFlowLine();
std::string DecodeAndVerifyFlowline(const std::string& flowLine);
std::string GetVpnStatus();
void SetConnectionMethod(const std::string& method);
void SetCacheDir(const std::string& cacheDir);
bool IsTunnelRunning();

std::string Login(const std::string& email, const std::string& password, const std::string& device);
std::string LoginByCode(const std::string& code, const std::string& device);

// Shared library callback and logging setup
void EnableVerboseLogs(bool enable);
void RegisterProgressHandler(std::function<void(std::string)> handler);

// Attempts to load the libdxcore_amd64.so from the given path. If path is empty, tries
// to locate libdxcore_amd64.so next to the running executable or in application folder.
// Returns true if the shared library was loaded and entrypoints found.
bool LoadCoreDll(const std::string& dllPath = "");
void UnloadCoreDll();

// Performs the two-step HMAC-SHA256 gateway handshake with libdxcore_amd64.so.
// Returns true only if both sides verify successfully. Must be called after LoadCoreDll.
bool PerformGatewayHandshake();
} // namespace defyx_core