# Temporary: Windows' Restart Manager closes the app while it sits in the tray.
# Our installer updates a running app this way.
param([string] $App)
. (Join-Path $PSScriptRoot 'common.ps1')
Set-Preference ForceClose 0
Set-Preference ServiceMode 2
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
namespace Tmp {
  public static class RestartManager {
    [DllImport("rstrtmgr.dll", CharSet = CharSet.Unicode)]
    static extern int RmStartSession(out uint session, int flags, StringBuilder key);
    [DllImport("rstrtmgr.dll", CharSet = CharSet.Unicode)]
    static extern int RmRegisterResources(uint session, uint files, string[] names,
        uint processes, IntPtr processList, uint services, IntPtr serviceList);
    [DllImport("rstrtmgr.dll")]
    static extern int RmShutdown(uint session, int flags, IntPtr callback);
    [DllImport("rstrtmgr.dll")]
    static extern int RmEndSession(uint session);

    // The result of closing what uses the file, by force once the time is up.
    public static int Close(string file) {
      uint session;
      int result = RmStartSession(out session, 0, new StringBuilder(64));
      if (result != 0) return result;
      result = RmRegisterResources(session, 1, new[] { file }, 0, IntPtr.Zero, 0, IntPtr.Zero);
      if (result == 0) result = RmShutdown(session, 1, IntPtr.Zero);
      RmEndSession(session);
      return result;
    }
  }
}
'@
$process = Start-App $App
$window = Wait-Window $process
$null = [Tmp.User32]::PostMessageW($window, 0x10, $zero, $zero)
Start-Sleep 2
Write-Host "update: in the tray: $(-not $process.HasExited -and -not [Tmp.User32]::IsWindowVisible($window))"
$start = Get-Date
$result = [Tmp.RestartManager]::Close($App)
$null = $process.WaitForExit(5000)
$detail = if ($process.HasExited) {
  'the app ended after {0:n1} s with exit code 0x{1:x8}' -f ($process.ExitTime - $start).TotalSeconds, $process.ExitCode
} else { 'the app is still running' }
Write-Host "update: result $result, $detail"
if (-not $process.HasExited) { Stop-Process $process -Force; throw 'It did not close.' }
if ($process.ExitCode -ne 0) { throw 'It was killed.' }
