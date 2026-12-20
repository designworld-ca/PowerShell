# 2026-12-20 v2 — Calculate segments from seconds, support spaces and never overwrite files.
# PowerShell 5.1+, ffprobe and ffmpeg on PATH. Stream copy cuts depend on keyframes.
# Example: .\VideoSplitWithFfmpeg.ps1 -Source .\Originals -Destination .\Clips [-Apply]
param([Parameter(Mandatory)][string]$Source, [Parameter(Mandatory)][string]$Destination,
      [ValidateRange(1,86400)][int]$Seconds=1140, [switch]$Apply)
$ErrorActionPreference='Stop'
$src = Get-Item -LiteralPath $Source
$dest = Get-Item -LiteralPath $Destination
if (!$src.PSIsContainer -or !$dest.PSIsContainer -or $src.FullName -eq $dest.FullName) {
    throw 'Choose different existing directories.'
}
foreach ($file in Get-ChildItem -LiteralPath $src.FullName -File -Filter '*.mp4') {
    $raw = & ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 $file.FullName
    if ($LASTEXITCODE -ne 0) { throw "Cannot read $($file.Name)" }
    $duration = [double]::Parse($raw, [Globalization.CultureInfo]::InvariantCulture)
    if (!($duration -gt 0) -or [double]::IsInfinity($duration)) { throw 'Invalid duration' }
    for ($index=0; $index * $Seconds -lt $duration; $index++) {
        $start = $index * $Seconds
        $out = Join-Path $dest.FullName ('{0}_{1}.mp4' -f $file.BaseName, ($index+1))
        if (Test-Path -LiteralPath $out) { throw "Output exists: $out" }
        if (!$Apply) { Write-Output "Would copy from second $start to $out"; continue }
        & ffmpeg -nostdin -n -ss $start -i $file.FullName -t $Seconds -c copy $out
        if ($LASTEXITCODE -ne 0) { throw "Failed to split $($file.Name)" }
    }
}
