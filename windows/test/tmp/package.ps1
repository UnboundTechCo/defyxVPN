# Temporary: signs a normal user in, over a remote desktop connection to this
# machine, and has that user install, update and remove the app as a package.
# The runner's own session runs everything as administrator, and there Windows
# ends a packaged app at once instead of asking it to close.
param([string] $AppDir)
. (Join-Path $PSScriptRoot 'common.ps1')
Write-Host "Windows build $([Environment]::OSVersion.Version)"
$folder = 'C:\defyx-package'
$results = "$folder\results"

New-Item -ItemType Directory $folder | Out-Null
$tools = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\*\x64\makeappx.exe' | Sort-Object FullName | Select-Object -Last 1
$makeappx = $tools.FullName
$signtool = Join-Path $tools.DirectoryName 'signtool.exe'
$certificate = New-SelfSignedCertificate -Type Custom -Subject 'CN=DefyxCheck' -KeyUsage DigitalSignature `
  -CertStoreLocation Cert:\LocalMachine\My -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
Export-Certificate -Cert $certificate -FilePath "$folder\check.cer" | Out-Null
foreach ($store in 'TrustedPeople', 'Root') {
  Import-Certificate "$folder\check.cer" -CertStoreLocation "Cert:\LocalMachine\$store" | Out-Null
}
Add-Type -AssemblyName System.Drawing

function New-PackageFolder([string] $Version) {
  $root = "$folder\$Version"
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
  & $makeappx pack /o /nv /d $root /p "$folder\$Version.msix" | Select-Object -Last 1 | Write-Host
  & $signtool sign /q /fd SHA256 /sm /s My /sha1 $certificate.Thumbprint "$folder\$Version.msix"
  if ($LASTEXITCODE -ne 0) { throw 'Signing failed.' }
  New-NetFirewallRule -DisplayName "Defyx package $Version" -Direction Outbound -Action Block `
    -Program "$env:ProgramFiles\WindowsApps\DefyxCheck_${Version}_x64__nxcvnvp24c0tt\DefyxVPN.exe" | Out-Null
}

New-PackageFolder '1.0.0.0'
New-PackageFolder '1.0.0.1'
Copy-Item "$PSScriptRoot\common.ps1", "$PSScriptRoot\package_as_user.ps1" $folder

$password = "Aa1!$([guid]::NewGuid().ToString('N').Substring(0, 20))"
$user = New-LocalUser -Name tester -Password (ConvertTo-SecureString $password -AsPlainText -Force)
Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $user # Users
Add-LocalGroupMember -SID 'S-1-5-32-555' -Member $user # Remote Desktop Users
# Nothing this user runs gets out, wherever it is installed.
New-NetFirewallRule -DisplayName 'Defyx tester' -Direction Outbound -Action Block `
  -LocalUser "D:(A;;CC;;;$($user.SID))" | Out-Null
New-Item -ItemType Directory $results | Out-Null
icacls.exe $results /grant "*$($user.SID):(OI)(CI)M" | Out-Null

# No questions at the first sign-in, and none from the client.
$oobe = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OOBE'
New-Item $oobe -Force | Out-Null
Set-ItemProperty $oobe DisablePrivacyExperience 1 -Type DWord
Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' EnableFirstLogonAnimation 0 -Type DWord
$server = 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server'
Set-ItemProperty $server fDenyTSConnections 0 -Type DWord
Set-ItemProperty "$server\WinStations\RDP-Tcp" UserAuthentication 0 -Type DWord
$client = 'HKCU:\Software\Microsoft\Terminal Server Client'
New-Item $client -Force | Out-Null
Set-ItemProperty $client AuthenticationLevelOverride 0 -Type DWord
cmdkey.exe /generic:TERMSRV/127.0.0.2 "/user:$env:COMPUTERNAME\tester" "/pass:$password" | Out-Null
Start-Process mstsc.exe -ArgumentList '/v:127.0.0.2 /w:1024 /h:768'

$session = $null
$deadline = (Get-Date).AddSeconds(120)
while (-not $session -and (Get-Date) -lt $deadline) {
  Start-Sleep 2
  $session = Get-Process explorer -IncludeUserName -ErrorAction SilentlyContinue |
    Where-Object UserName -like '*\tester' | Select-Object -First 1
}
if (-not $session) {
  query.exe session
  $bitmap = New-Object System.Drawing.Bitmap 1024, 768
  [System.Drawing.Graphics]::FromImage($bitmap).CopyFromScreen(0, 0, 0, 0, $bitmap.Size)
  $bitmap.Save("$PWD\screen.png")
  throw 'The test user did not get signed in.'
}
Write-Host "Signed in to session $($session.SessionId)"

$since = Get-Date
$log = "$results\package.txt"
Register-ScheduledTask -TaskName check `
  -Principal (New-ScheduledTaskPrincipal -UserId "$env:COMPUTERNAME\tester" -LogonType Interactive -RunLevel Limited) `
  -Action (New-ScheduledTaskAction -Execute powershell.exe -Argument (
    "-NoProfile -ExecutionPolicy Bypass -Command `"& '$folder\package_as_user.ps1' '$folder' *> '$log'; " +
    "'done' | Set-Content '$results\done.txt'`"")) | Out-Null
Start-ScheduledTask check
$deadline = (Get-Date).AddSeconds(240)
while (-not (Test-Path "$results\done.txt") -and (Get-Date) -lt $deadline) { Start-Sleep 1 }
if (Test-Path $log) { Get-Content $log } else { Write-Host 'No results.' }
Start-Sleep 5
Show-CrashEvents $since
Write-Host '== deployment log'
Get-WinEvent -ErrorAction SilentlyContinue -FilterHashtable @{
  LogName = 'Microsoft-Windows-AppXDeploymentServer/Operational'; StartTime = $since
} | Where-Object { $_.Message -match 'DefyxCheck|TerminateApplications' } | Select-Object -First 20 |
  ForEach-Object { Write-Host "  [$($_.Id)] $($_.TimeCreated.ToString('HH:mm:ss.f')) $(($_.Message -split "`r?`n")[0])" }
Get-ChildItem "$env:ProgramData\Microsoft\Windows\WER\Report*" -Directory -ErrorAction SilentlyContinue |
  Get-ChildItem -ErrorAction SilentlyContinue | Where-Object Name -match 'Defyx' |
  ForEach-Object { Write-Host "  report: $($_.Name)" }
if (-not (Test-Path "$results\done.txt")) { throw 'The check did not finish.' }
