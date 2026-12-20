# 2026-12-20 v2 — Preview provisioned Xbox packages. Remove only with -Apply.
# Elevated Windows PowerShell with DISM. Example: .\RemoveXboxApps.ps1 [-Apply]
[CmdletBinding(SupportsShouldProcess)]
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
foreach ($package in Get-AppxProvisionedPackage -Online) {
    if ($package.PackageName -notmatch 'xbox') { continue }
    if (!$Apply) { Write-Output "Would remove $($package.PackageName)"; continue }
    if ($PSCmdlet.ShouldProcess($package.PackageName, 'Remove provisioning')) {
        Remove-AppxProvisionedPackage -Online -PackageName $package.PackageName
    }
}
