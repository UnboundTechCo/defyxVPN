# Temporary: starts and closes the app again and again ("Force close" on, so
# that the X ends it in every version) and counts how it ended.
param([string] $App, [int] $Runs = 15)
. (Join-Path $PSScriptRoot 'common.ps1')
Set-Preference ForceClose 1
Set-Preference ServiceMode 2
$since = Get-Date
$codes = foreach ($run in 1..$Runs) {
  $process = Start-App $App
  $window = Wait-Window $process
  Start-Sleep -Milliseconds (($run % 5) * 400)
  if ($window -ne $zero) { $null = [Tmp.User32]::PostMessageW($window, 0x10, $zero, $zero) }
  if ($process.WaitForExit(20000)) { '0x{0:x8}' -f $process.ExitCode } else {
    'still running'; Stop-Process $process -Force
  }
}
$codes | Group-Object | ForEach-Object { Write-Host "$($_.Count) x $($_.Name)" }
Start-Sleep 3
Show-CrashEvents $since
