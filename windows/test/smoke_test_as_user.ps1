# The checks of smoke_test.ps1, which runs this as the test user. Writes a line
# per check to $Log; the exit code is the number of failed ones.
param(
  [Parameter(Mandatory)] [string] $App,
  [Parameter(Mandatory)] [string] $Log
)
$ErrorActionPreference = 'Stop'
$script:failed = 0

function Write-Check([bool] $Passed, [string] $Name, [string] $Detail = '') {
  if (-not $Passed) { $script:failed++ }
  $line = '{0}  {1}' -f $(if ($Passed) { 'PASS' } else { 'FAIL' }), $Name
  if ($Detail) { $line += " ($Detail)" }
  Add-Content $Log $line -Encoding UTF8
}

trap {
  Write-Check $false 'the checks ran to the end' "$_"
  exit $script:failed
}

# Add-Type compiles in TEMP, and can't in a folder named in other letters.
$env:TEMP = $env:TMP = Split-Path $Log
Add-Type -Namespace SmokeTest -Name User32 -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)]
public static extern IntPtr FindWindowW(string windowClass, string title);
[DllImport("user32.dll")]
public static extern bool IsWindowVisible(IntPtr window);
[DllImport("user32.dll")]
public static extern bool PostMessageW(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);
[DllImport("user32.dll")]
public static extern IntPtr SendMessageTimeoutW(IntPtr window, uint message,
    IntPtr wParam, IntPtr lParam, uint flags, uint milliseconds, out IntPtr result);
'@
Add-Type -Namespace SmokeTest -Name Ntdll -MemberDefinition @'
[DllImport("ntdll.dll")]
public static extern int NtQueryInformationProcess(IntPtr process, int kind,
    out uint value, int size, IntPtr returnedSize);
'@

# The environment is still that of the account that started this.
$env:USERPROFILE = [Environment]::GetFolderPath('UserProfile')
$env:APPDATA = [Environment]::GetFolderPath('ApplicationData')
$env:LOCALAPPDATA = [Environment]::GetFolderPath('LocalApplicationData')
$env:TEMP = $env:TMP = Join-Path $env:LOCALAPPDATA 'Temp'
New-Item -ItemType Directory -Force $env:TEMP | Out-Null

$internetSettings = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'

# As the core does when it connects in "System Proxy" mode.
function Set-CoreProxy {
  Set-ItemProperty $internetSettings ProxyServer '127.0.0.1:5000'
  Set-ItemProperty $internetSettings ProxyEnable 1 -Type DWord
}

function Test-ProxyOff {
  $settings = Get-ItemProperty $internetSettings
  return $settings.ProxyEnable -eq 0 -and -not $settings.ProxyServer
}

function Get-ExitDetail([System.Diagnostics.Process] $Process) {
  if (-not $Process.HasExited) { return 'still running' }
  return 'exit code 0x{0:x8}' -f $Process.ExitCode
}

# Whether Windows would record a crash: the process's SEM_NOGPFAULTERRORBOX is
# off.
function Test-CrashRecording([System.Diagnostics.Process] $Process) {
  $ProcessDefaultHardErrorMode = 12
  $mode = [uint32] 0
  $status = [SmokeTest.Ntdll]::NtQueryInformationProcess($Process.Handle,
    $ProcessDefaultHardErrorMode, [ref] $mode, 4, [IntPtr]::Zero)
  return $status -eq 0 -and ($mode -band 2) -eq 0
}

function Get-AppWindow {
  return [SmokeTest.User32]::FindWindowW('FLUTTER_RUNNER_WIN32_WINDOW', 'DefyxVPN')
}

# Whether the window became visible, or hidden, before the time was up.
function Wait-Visible([System.Diagnostics.Process] $Process, [bool] $Visible, [int] $Seconds) {
  $deadline = (Get-Date).AddSeconds($Seconds)
  while (-not $Process.HasExited -and (Get-Date) -lt $deadline) {
    $window = Get-AppWindow
    if ($window -ne [IntPtr]::Zero -and
        [SmokeTest.User32]::IsWindowVisible($window) -eq $Visible) {
      return $true
    }
    Start-Sleep -Milliseconds 250
  }
  return $false
}

# An older version ran before, and left its files in the core's folder.
$coreFolder = Join-Path $env:LOCALAPPDATA 'DefyxVPN\defyx'
$lastFlowline = Join-Path $coreFolder 'flowline_cache.dfx'
$oldFiles = (Join-Path $coreFolder 'old.dfx'), (Join-Path $coreFolder 'old\old.dfx')
$preferences = Join-Path $env:APPDATA 'de.unboundtech.defyxvpn\DefyxVPN'
New-Item -ItemType Directory -Force $preferences, (Split-Path $oldFiles[1]) | Out-Null
Set-Content (Join-Path $preferences 'shared_preferences.json') `
  '{"flutter.last_app_version":"0.0.1"}' -Encoding Ascii
Set-Content (@($lastFlowline) + $oldFiles) 'left by 0.0.1' -Encoding Ascii
Set-ItemProperty $oldFiles[0] IsReadOnly $true

# "System Proxy" mode, with the proxy a killed run left on.
New-Item 'HKCU:\Software\DefyxVPN' -Force | Out-Null
Set-ItemProperty 'HKCU:\Software\DefyxVPN' ServiceMode 1 -Type DWord
Set-CoreProxy

$process = Start-Process $App -PassThru
$null = $process.Handle # keeps ExitCode readable after the end
$opened = Wait-Visible $process $true 90
Write-Check $opened "the window opens, in $env:USERPROFILE" (Get-ExitDetail $process)
Write-Check (Test-ProxyOff) 'the start turns off the proxy a killed run left on'
$left = @($oldFiles | Where-Object { Test-Path $_ })
Write-Check ($left.Count -eq 0) 'an update clears the old files of the core' "$left"
$kept = (Test-Path $lastFlowline) -and (Get-Content $lastFlowline) -eq 'left by 0.0.1'
Write-Check $kept 'an update keeps the last downloaded flowline'

if (-not $process.HasExited) {
  Set-CoreProxy
  $window = Get-AppWindow

  # The X of the window, as an app people closed is what Windows updates.
  $WM_CLOSE = 0x10
  $null = [SmokeTest.User32]::PostMessageW($window, $WM_CLOSE, [IntPtr]::Zero, [IntPtr]::Zero)
  Write-Check (Wait-Visible $process $false 10) 'closing the window leaves it in the tray' `
    (Get-ExitDetail $process)

  Write-Check (Test-CrashRecording $process) 'Windows records its crashes'

  # What Windows sends an app before it updates or uninstalls it.
  $WM_QUERYENDSESSION = 0x11
  $WM_ENDSESSION = 0x16
  $ENDSESSION_CLOSEAPP = [IntPtr] 1
  $answer = [IntPtr]::Zero
  $null = [SmokeTest.User32]::SendMessageTimeoutW($window, $WM_QUERYENDSESSION,
    [IntPtr]::Zero, $ENDSESSION_CLOSEAPP, 0, 10000, [ref] $answer)
  Write-Check ($answer -ne [IntPtr]::Zero) 'it agrees to close'
  $asked = Get-Date
  $null = [SmokeTest.User32]::SendMessageTimeoutW($window, $WM_ENDSESSION,
    [IntPtr] 1, $ENDSESSION_CLOSEAPP, 0, 10000, [ref] $answer)

  $closed = $process.WaitForExit(20000)
  Write-Check $closed 'it closes when Windows asks' `
    ('{0} after {1:n1} s' -f (Get-ExitDetail $process), ((Get-Date) - $asked).TotalSeconds)
  if ($closed) {
    Write-Check ($process.ExitCode -eq 0) 'it closes without a crash' (Get-ExitDetail $process)
  } else {
    Stop-Process $process -Force
  }
  Write-Check (Test-ProxyOff) 'closing turns the proxy off'
}

exit $script:failed
