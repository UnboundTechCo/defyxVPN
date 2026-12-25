# Temporary: installs the app as a package, as the Store does, and updates and
# removes it while it sits in the tray.
param([string] $AppDir, [string] $Label)
. (Join-Path $PSScriptRoot 'common.ps1')

Set-Preference ForceClose 0
Set-Preference ServiceMode 2
Write-Host "Windows build $([Environment]::OSVersion.Version)"

$unlock = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock'
if (-not (Test-Path $unlock)) { New-Item $unlock -Force | Out-Null }
Set-ItemProperty $unlock AllowDevelopmentWithoutDevLicense 1 -Type DWord

Add-Type -AssemblyName System.Drawing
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

function New-PackageFolder([string] $Version) {
  $root = "C:\defyx-package-$Label-$Version"
  New-Item -ItemType Directory -Force $root | Out-Null
  Copy-Item "$AppDir\*" $root -Recurse -Force
  (New-Object System.Drawing.Bitmap 150, 150).Save("$root\logo.png", [System.Drawing.Imaging.ImageFormat]::Png)
  @"
<?xml version="1.0" encoding="utf-8"?>
<Package xmlns="http://schemas.microsoft.com/appx/manifest/foundation/windows10"
  xmlns:uap="http://schemas.microsoft.com/appx/manifest/uap/windows10"
  xmlns:rescap="http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities"
  IgnorableNamespaces="uap rescap">
  <Identity Name="DefyxCheck" Publisher="CN=DefyxCheck" Version="$Version" ProcessorArchitecture="x64" />
  <Properties>
    <DisplayName>Defyx check</DisplayName>
    <PublisherDisplayName>Defyx check</PublisherDisplayName>
    <Logo>logo.png</Logo>
  </Properties>
  <Dependencies>
    <TargetDeviceFamily Name="Windows.Desktop" MinVersion="10.0.17763.0" MaxVersionTested="10.0.22621.0" />
  </Dependencies>
  <Resources><Resource Language="en-us" /></Resources>
  <Applications>
    <Application Id="App" Executable="DefyxVPN.exe" EntryPoint="Windows.FullTrustApplication">
      <uap:VisualElements DisplayName="Defyx check" Description="Defyx check"
        BackgroundColor="transparent" Square150x150Logo="logo.png" Square44x44Logo="logo.png" />
    </Application>
  </Applications>
  <Capabilities><rescap:Capability Name="runFullTrust" /></Capabilities>
</Package>
"@ | Set-Content "$root\AppxManifest.xml" -Encoding UTF8
  New-NetFirewallRule -DisplayName "Defyx package $Label $Version" -Direction Outbound `
    -Program "$root\DefyxVPN.exe" -Action Block | Out-Null
  return "$root\AppxManifest.xml"
}

function Measure-Servicing([string] $Name, [scriptblock] $Action) {
  $id = "$((Get-AppxPackage DefyxCheck).PackageFamilyName)!App"
  $process = Get-Process -Id ([Tmp.Package]::Start($id))
  $null = $process.Handle
  $window = Wait-Window $process
  if ($window -eq $zero) { Write-Host "$Name`: no window, exited: $($process.HasExited)"; return }
  $null = [Tmp.User32]::PostMessageW($window, 0x10, $zero, $zero)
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

$since = Get-Date
$first = New-PackageFolder '1.0.0.0'
$second = New-PackageFolder '1.0.0.1'
$third = New-PackageFolder '1.0.0.2'
Add-AppxPackage -Register $first
Get-Process sihost, explorer | ForEach-Object { Write-Host "$($_.Name) level $([Tmp.Package]::Level($_.Id))" }
Measure-Servicing 'update' { Add-AppxPackage -Register $second -ForceTargetApplicationShutdown }
Write-Host "installed: $((Get-AppxPackage DefyxCheck).Version)"
Measure-Servicing 'update, all apps of the package' { Add-AppxPackage -Register $third -ForceApplicationShutdown }
Write-Host "installed: $((Get-AppxPackage DefyxCheck).Version)"
Measure-Servicing 'uninstall' { Remove-AppxPackage (Get-AppxPackage DefyxCheck).PackageFullName }
Start-Sleep 10
Show-CrashEvents $since
Write-Host '== deployment log'
Get-WinEvent -ErrorAction SilentlyContinue -FilterHashtable @{
  LogName = 'Microsoft-Windows-AppXDeploymentServer/Operational'; StartTime = $since
} | Where-Object { $_.Message -match 'quiesc|terminat|shut|in use|running' } | Select-Object -First 25 |
  ForEach-Object { Write-Host "  [$($_.Id)] $(($_.Message -split "`r?`n")[0])" }
