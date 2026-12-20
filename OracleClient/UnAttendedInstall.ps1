# 2026-12-20 v2 — Preflight both Oracle clients and configuration files. Preview by default.
# Elevated Windows PowerShell. Example: .\UnAttendedInstall.ps1 -Media D:\Install [-Apply] [-Restart]
# Use trusted local Oracle media and reviewed registry files. No automatic restart without both switches.
param([Parameter(Mandatory)][string]$Media,[switch]$Apply,[switch]$Restart)
$ErrorActionPreference='Stop'
if ((Get-WinSystemLocale).Name -notin 'en-CA','en-US') { throw 'English system locale required.' }
$paths=@('win32_12201_client\client32\setup.exe','OracleClient\Software\win32_12201_client\client32\response\client32.rsp',
         'winx64_12201_client\client\setup.exe','winx64_12201_client\client\response\client64.rsp',
         'TNS_ADMIN\tnsnames.ora','TNS_ADMIN\sqlnet.ora','OracleClient\Registry\64BITORAENV.reg',
         'Registry\32BITORAENV.reg','Registry\ENVVARIABLE.reg')
$files = foreach ($relative in $paths) {
    $item = Get-Item -LiteralPath (Join-Path $Media $relative)
    if ($item.PSIsContainer) { throw "Expected file: $relative" }
    $item.FullName
}
if (!$Apply) { $files; Write-Output "Preview: install both clients, copy TNS files and import registry files. Restart: $Restart"; return }
for ($i=0; $i -le 2; $i+=2) {
    $arguments = '-silent -waitforcompletion -responseFile "{0}"' -f $files[($i+1)]
    $proc = Start-Process -FilePath $files[$i] -ArgumentList $arguments -PassThru -Wait
    if ($proc.ExitCode -ne 0) { throw "Installer status $($proc.ExitCode). Check Oracle logs before continuing." }
}
$tns='C:\TNSMaster'
New-Item -Path $tns -ItemType Directory -Force | Out-Null
Copy-Item -LiteralPath $files[4],$files[5] -Destination $tns -Force
foreach ($entry in $files[6..8]) {
    & reg.exe import $entry
    if ($LASTEXITCODE -ne 0) { throw "Registry import failed: $entry" }
}
if ($Restart) { Restart-Computer }
