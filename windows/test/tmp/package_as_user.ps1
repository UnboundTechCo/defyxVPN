# Temporary: runs in the session of a normal user, started by package.ps1.
param([string] $Folder)
. (Join-Path $PSScriptRoot 'common.ps1')
Set-Preference ForceClose 0
Set-Preference ServiceMode 2

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace Tmp {
  [ComImport, Guid("2e941141-7f97-4756-ba1d-9decde894a3d"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IApplicationActivationManager {
    [PreserveSig] int ActivateApplication([MarshalAs(UnmanagedType.LPWStr)] string id,
        [MarshalAs(UnmanagedType.LPWStr)] string arguments, int options, out uint processId);
  }
  [ComImport, Guid("45BA127D-10A8-46EA-8AB7-56EA9078943C")]
  class ApplicationActivationManager { }
  public static class Package {
    [DllImport("advapi32.dll")] static extern bool OpenProcessToken(IntPtr process, uint access, out IntPtr token);
    [DllImport("advapi32.dll")] static extern bool GetTokenInformation(IntPtr token, int kind, IntPtr data, int size, out int needed);
    [DllImport("advapi32.dll")] static extern IntPtr GetSidSubAuthority(IntPtr sid, uint index);
    [DllImport("kernel32.dll")] static extern IntPtr OpenProcess(uint access, bool inherit, int id);
    // 0x2000 is a normal app, 0x3000 one run as administrator.
    public static string Level(int id) {
      IntPtr token; int needed; IntPtr data = Marshal.AllocHGlobal(256);
      if (!OpenProcessToken(OpenProcess(0x1000, false, id), 8, out token)) return "?";
      if (!GetTokenInformation(token, 25, data, 256, out needed)) return "?";
      return "0x" + Marshal.ReadInt32(GetSidSubAuthority(Marshal.ReadIntPtr(data), 0)).ToString("x");
    }
    public static uint Start(string id) {
      uint processId;
      var manager = (IApplicationActivationManager) new ApplicationActivationManager();
      Marshal.ThrowExceptionForHR(manager.ActivateApplication(id, null, 0, out processId));
      return processId;
    }
  }
}
'@

function Measure-Servicing([string] $Name, [bool] $Tray, [scriptblock] $Action) {
  $id = "$((Get-AppxPackage DefyxCheck).PackageFamilyName)!App"
  $process = Get-Process -Id ([Tmp.Package]::Start($id))
  $null = $process.Handle
  $window = Wait-Window $process
  if ($window -eq $zero) { Write-Host "$Name`: no window, exited: $($process.HasExited)"; return }
  if ($Tray) { $null = [Tmp.User32]::PostMessageW($window, 0x10, $zero, $zero) }
  Start-Sleep 3
  Write-Host "$Name`: level $([Tmp.Package]::Level($process.Id)), in the tray: $(-not $process.HasExited -and -not [Tmp.User32]::IsWindowVisible($window))"
  $start = Get-Date
  try { & $Action } catch { Write-Host "$Name`: $_" }
  $took = ((Get-Date) - $start).TotalSeconds
  $null = $process.WaitForExit(45000)
  if ($process.HasExited) {
    Write-Host ('{0}: took {1:n1} s; the app ended after {2:n1} s with exit code 0x{3:x8}' -f
      $Name, $took, ($process.ExitTime - $start).TotalSeconds, $process.ExitCode)
  } else {
    Write-Host ('{0}: took {1:n1} s; the app is still running' -f $Name, $took)
    Stop-Process $process -Force
  }
}

Get-Process sihost, explorer | Where-Object SessionId -eq (Get-Process -Id $PID).SessionId |
  ForEach-Object { Write-Host "$($_.Name) level $([Tmp.Package]::Level($_.Id))" }
Add-AppxPackage "$Folder\1.0.0.0.msix"
$package = Get-AppxPackage DefyxCheck
Write-Host "installed: $($package.Version), signature $($package.SignatureKind)"
if ($package.InstallLocation -notlike '*\WindowsApps\DefyxCheck_1.0.0.0_x64__nxcvnvp24c0tt') { throw $package.InstallLocation }
Measure-Servicing 'update' $true { Add-AppxPackage "$Folder\1.0.0.1.msix" -ForceTargetApplicationShutdown }
Write-Host "installed: $((Get-AppxPackage DefyxCheck).Version)"
Measure-Servicing 'uninstall' $true { Remove-AppxPackage (Get-AppxPackage DefyxCheck).PackageFullName }
Add-AppxPackage "$Folder\1.0.0.0.msix"
Measure-Servicing 'uninstall, window open' $false { Remove-AppxPackage (Get-AppxPackage DefyxCheck).PackageFullName }
