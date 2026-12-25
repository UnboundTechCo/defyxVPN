# Temporary: in VPN mode a second process, run as administrator, holds the
# tunnel. Does it end when the app is gone, and does the network come back? This
# script takes the app's place, as the app starts it only once it is connected.
param([string] $App)
. (Join-Path $PSScriptRoot 'common.ps1')
$began = Get-Date

function Get-State {
  $adapters = @(Get-NetAdapter | Where-Object Status -eq 'Up').Count
  curl.exe -s -o NUL -m 8 https://github.com
  "adapters up: $adapters, network: $($LASTEXITCODE -eq 0)"
}

function Read-Message([System.IO.StreamReader] $Reader, [string] $Type) {
  $deadline = (Get-Date).AddSeconds(60)
  while ((Get-Date) -lt $deadline) {
    $line = $Reader.ReadLineAsync()
    if (-not $line.Wait(60000) -or $null -eq $line.Result) { break }
    $message = $line.Result | ConvertFrom-Json
    if ($message.type -eq $Type) { return $message }
  }
  throw "No $Type from the helper."
}

$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
$listener.Start()
$session = "$env:RUNNER_TEMP\session.json"
@{ port = $listener.LocalEndpoint.Port; token = 'check' } | ConvertTo-Json -Compress |
  Set-Content $session -Encoding ascii
$bad = 0
foreach ($run in 1..3) {
  Write-Host "tunnel ${run}: before: $(Get-State)"
  $process = Start-Process $App -ArgumentList '--tun', '--session', $session -PassThru
  $null = $process.Handle
  $accept = $listener.AcceptTcpClientAsync()
  if (-not $accept.Wait(60000)) { throw 'The helper did not connect.' }
  $client = $accept.Result
  $reader = New-Object System.IO.StreamReader($client.GetStream())
  $writer = New-Object System.IO.StreamWriter($client.GetStream())
  $writer.AutoFlush = $true
  $null = Read-Message $reader 'hello'
  $writer.WriteLine('{"type":"command","id":1,"name":"start"}')
  $started = (Read-Message $reader 'reply').ok
  Start-Sleep 2
  Write-Host "tunnel ${run}: started: $started; $(Get-State)"

  $start = Get-Date
  $client.Close()
  if ($process.WaitForExit(40000)) {
    Write-Host ('tunnel {0}: the app is gone; the helper ended after {1:n1} s with exit code 0x{2:x8}' -f
      $run, ($process.ExitTime - $start).TotalSeconds, $process.ExitCode)
  } else {
    Write-Host "tunnel ${run}: the app is gone; the helper is still running"
    Stop-Process $process -Force
  }
  Start-Sleep 2
  $after = Get-State
  Write-Host "tunnel ${run}: after: $after"
  if (-not $started -or $after -notmatch 'network: True' -or $process.ExitCode -ne 0) { $bad++ }
}
Show-CrashEvents $began
if ($bad) { throw "$bad of 3 runs were not as they should be." }
