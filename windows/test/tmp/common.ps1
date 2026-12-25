# Temporary, for tmp-windows-check.yml.
$ErrorActionPreference = 'Stop'
Add-Type -Namespace Tmp -Name User32 -MemberDefinition @'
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
$zero = [IntPtr]::Zero
$internetSettings = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
$preferences = 'HKCU:\Software\DefyxVPN'

function Get-AppWindow { [Tmp.User32]::FindWindowW('FLUTTER_RUNNER_WIN32_WINDOW', 'DefyxVPN') }

function Wait-Window($Process, [int] $Seconds = 60) {
  $deadline = (Get-Date).AddSeconds($Seconds)
  while (-not $Process.HasExited -and (Get-Date) -lt $deadline) {
    $window = Get-AppWindow
    if ($window -ne $zero -and [Tmp.User32]::IsWindowVisible($window)) { return $window }
    Start-Sleep -Milliseconds 100
  }
  return $zero
}

function Start-App([string] $App) {
  $process = Start-Process $App -PassThru
  $null = $process.Handle
  return $process
}

function Set-Preference([string] $Name, [int] $Value) {
  if (-not (Test-Path $preferences)) { New-Item $preferences -Force | Out-Null }
  Set-ItemProperty $preferences $Name $Value -Type DWord
}

function Show-CrashEvents([datetime] $Since) {
  $events = Get-WinEvent -ErrorAction SilentlyContinue -FilterHashtable @{
    LogName = 'Application'; Id = 1000, 1001, 1002; StartTime = $Since
  } | Where-Object { $_.Message -match 'Defyx' }
  Write-Host "Crash and hang events for the app: $(@($events).Count)"
  foreach ($event in $events) {
    $text = ($event.Message -split "`r?`n" | Where-Object { $_ } | Select-Object -First 12) -join ' | '
    Write-Host "  [$($event.Id)] $text"
  }
}
