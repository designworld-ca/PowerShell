# 2026-12-20 v2.0 — Preserve the root, skip links, fail on read errors and preview deletions.
# Windows PowerShell 5.1+. Example: .\RemoveEmptyFolders.ps1 -Path D:\Books [-Apply]
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][string]$Path, [switch]$Apply)
$ErrorActionPreference = 'Stop'
$root = Get-Item -LiteralPath $Path -Force
if ($root -isnot [IO.DirectoryInfo] -or ($root.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw 'Choose a real filesystem directory.'
}
function Test-EmptySubtree([IO.DirectoryInfo]$Folder) {
    $empty = $true
    foreach ($child in Get-ChildItem -Force -LiteralPath $Folder.FullName) {
        if (!$child.PSIsContainer -or ($child.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            $empty = $false
            continue
        }
        if (!(Test-EmptySubtree $child)) { $empty = $false; continue }
        if (!$Apply) { Write-Host "Would remove $($child.FullName)"; continue }
        if ($PSCmdlet.ShouldProcess($child.FullName, 'Remove empty directory')) {
            # Non-recursive deletion fails if another process has since added content.
            [IO.Directory]::Delete($child.FullName, $false)
        } else { $empty = $false }
    }
    return $empty
}
$null = Test-EmptySubtree $root
