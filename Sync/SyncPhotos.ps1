# 2026-12-20 v2 — Require an explicit batch path and -Apply. Preserve execution policy.
# Example: .\SyncPhotos.ps1 -BatchFile .\BatchRun.ffs_batch [-Apply]
# Preview describes the job only. Inspect the comparison in FreeFileSync before applying.
param([Parameter(Mandatory)][string]$BatchFile, [switch]$Apply,
      [string]$Executable = "$env:ProgramFiles\FreeFileSync\FreeFileSync.exe")
$ErrorActionPreference = 'Stop'
$job = Get-Item -LiteralPath $BatchFile
if ($job.Extension -ne '.ffs_batch' -or $job.PSIsContainer) { throw 'Expected a FreeFileSync batch file.' }
if (!$Apply) { Write-Output "Would launch $Executable with $($job.FullName)"; return }
$p = Start-Process -FilePath $Executable -ArgumentList ('"{0}"' -f $job.FullName) -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "FreeFileSync returned $($p.ExitCode)" }
