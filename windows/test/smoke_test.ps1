# Starts and closes the built app as a Windows user whose folder isn't in
# English letters. smoke_test_as_user.ps1 has the checks: each is something the
# Microsoft Store's crash reports showed going wrong.
#
# Needs an administrator, and a machine nobody uses (a CI runner): it adds a
# user and a firewall rule.
#
#   powershell -File windows/test/smoke_test.ps1 -AppDir build/windows/x64/runner/Release
param(
  [Parameter(Mandatory)] [string] $AppDir,
  # Cyrillic "Ivan", by code point: Windows PowerShell reads a script without a
  # byte order mark in the PC's code page.
  [string] $UserName = (-join [char[]] (0x0418, 0x0432, 0x0430, 0x043D)),
  [int] $TimeoutSeconds = 300
)
$ErrorActionPreference = 'Stop'

$root = Join-Path $env:SystemDrive 'defyx-smoke-test'
$app = Join-Path $root 'app'
$results = Join-Path $root 'results'
if (Test-Path $root) { Remove-Item $root -Recurse -Force }
New-Item -ItemType Directory -Force $app, $results | Out-Null
Copy-Item (Join-Path $AppDir '*') $app -Recurse -Force
$checks = Join-Path $root 'smoke_test_as_user.ps1'
Copy-Item (Join-Path $PSScriptRoot 'smoke_test_as_user.ps1') $checks -Force

# Offline: it is a build with the real keys, and a test is not a user to count.
$exe = Join-Path $app 'DefyxVPN.exe'
Set-NetFirewallProfile -All -Enabled True -DefaultInboundAction Allow -DefaultOutboundAction Allow
New-NetFirewallRule -DisplayName 'Defyx smoke test' -Direction Outbound `
  -Program $exe -Action Block | Out-Null

$password = ConvertTo-SecureString "Aa1!$([guid]::NewGuid())" -AsPlainText -Force
$user = New-LocalUser -Name $UserName -Password $password
Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $user # Users
icacls $results /grant "*$($user.SID):(OI)(CI)M" | Out-Null

$log = Join-Path $results 'checks.txt'
$process = Start-Process powershell.exe -PassThru -LoadUserProfile `
  -Credential ([pscredential]::new("$env:COMPUTERNAME\$UserName", $password)) `
  -WorkingDirectory $root `
  -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File $checks -App $exe -Log $log"
$null = $process.Handle # keeps ExitCode readable after the end
$ended = $process.WaitForExit($TimeoutSeconds * 1000)

if (Test-Path $log) { Get-Content $log -Encoding UTF8 }
if (-not $ended) { throw "The checks did not end within $TimeoutSeconds seconds." }
if ($process.ExitCode -ne 0) { throw 'The smoke test failed.' }
