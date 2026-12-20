# 2026-12-20 v2 — Validate local files and preview removal. No forced reboot or directory deletion.
# Elevated Windows PowerShell. Example: .\Uninstall32bit.ps1 -ClientHome D:\Oracle\client32 -ResponseFile .\local.rsp [-Apply]
param([Parameter(Mandatory)][string]$ClientHome,[Parameter(Mandatory)][string]$ResponseFile,[switch]$Apply)
$ErrorActionPreference='Stop'
$bat = Get-Item -LiteralPath (Join-Path $ClientHome 'deinstall\deinstall.bat')
$rsp = Get-Item -LiteralPath $ResponseFile
if (Select-String -LiteralPath $rsp.FullName -SimpleMatch 'EXAMPLE-NODE','example.invalid') { throw 'Configure a local response file first.' }
if (!$Apply) { Write-Output "Would run $($bat.FullName) with $($rsp.FullName)"; return }
& $bat.FullName -silent -paramFile $rsp.FullName
if ($LASTEXITCODE -ne 0) { throw "Check deinstaller status $LASTEXITCODE before continuing." }
