# Temporary: which proxies the app turns off, and which it leaves alone.
param([string] $App)
. (Join-Path $PSScriptRoot 'common.ps1')
Set-Preference ForceClose 1
$failed = 0
$core = '127.0.0.1:5000'
$long = 'http=127.0.0.1:5000;https=127.0.0.1:5000;ftp=127.0.0.1:5000'
$cases = @(
  @{ Mode = 1; Server = $core; Off = $true;  Name = 'System Proxy mode, the core''s address' }
  @{ Mode = 1; Server = '10.1.2.3:8080'; Off = $false; Name = 'System Proxy mode, the user''s own proxy' }
  @{ Mode = 1; Server = '127.0.0.1:50001'; Off = $false; Name = 'System Proxy mode, an address that starts the same' }
  @{ Mode = 1; Server = $long; Off = $false; Name = 'System Proxy mode, a long list' }
  @{ Mode = 0; Server = $core; Off = $false; Name = 'Proxy Service mode, the core''s address set by hand' }
  @{ Mode = 2; Server = $core; Off = $false; Name = 'VPN mode, the core''s address' }
)
foreach ($case in $cases) {
  Set-Preference ServiceMode $case.Mode
  foreach ($moment in 'start', 'exit') {
    if ($moment -eq 'exit') { $process = Start-App $App; $window = Wait-Window $process }
    Set-ItemProperty $internetSettings ProxyServer $case.Server
    Set-ItemProperty $internetSettings ProxyOverride 'example.test'
    Set-ItemProperty $internetSettings ProxyEnable 1 -Type DWord
    if ($moment -eq 'start') { $process = Start-App $App; $window = Wait-Window $process }
    else { $null = [Tmp.User32]::PostMessageW($window, 0x10, $zero, $zero); $null = $process.WaitForExit(20000) }
    $now = Get-ItemProperty $internetSettings
    if (-not $process.HasExited) { Stop-Process $process -Force; $process.WaitForExit() }
    $off = $now.ProxyEnable -eq 0 -and $now.ProxyServer -eq '' -and $now.ProxyOverride -eq ''
    $kept = $now.ProxyEnable -eq 1 -and $now.ProxyServer -eq $case.Server -and $now.ProxyOverride -eq 'example.test'
    $passed = if ($case.Off) { $off } else { $kept }
    if (-not $passed) { $failed++ }
    Write-Host ('{0}  {1}, at {2}: {3}' -f $(if ($passed) { 'PASS' } else { 'FAIL' }), $case.Name, $moment,
      $(if ($off) { 'turned off' } elseif ($kept) { 'left alone' } else { "changed: $($now.ProxyEnable) '$($now.ProxyServer)' '$($now.ProxyOverride)'" }))
  }
}
Set-ItemProperty $internetSettings ProxyEnable 0 -Type DWord
Set-ItemProperty $internetSettings ProxyServer ''

# A shutdown that another app cancels must not close it; X must not either.
Set-Preference ForceClose 0
$process = Start-App $App
$window = Wait-Window $process
$answer = $zero
$null = [Tmp.User32]::SendMessageTimeoutW($window, 0x11, $zero, $zero, 0, 10000, [ref] $answer)
$null = [Tmp.User32]::SendMessageTimeoutW($window, 0x16, $zero, $zero, 0, 10000, [ref] $answer)
Start-Sleep 3
$alive = -not $process.HasExited
if (-not $alive) { $failed++ }
Write-Host ('{0}  a cancelled shutdown leaves it running' -f $(if ($alive) { 'PASS' } else { 'FAIL' }))
if ($alive) { Stop-Process $process -Force }
if ($failed) { throw "$failed checks failed" }
