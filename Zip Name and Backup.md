# zip a folder, give it a name based on the date and move it to a backup location

$sourcefolder      = "$env:USERPROFILE\Documents\test"
$destinationfolder = "$env:USERPROFILE\Downloads\testbackup\"
$destinationzip    = "test.zip"
$ziptimestamp      = Get-Date -format yyyyMMdd;
$destinationpath   = $destinationfolder + $ziptimestamp + $destinationzip


Compress-Archive -Path $sourcefolder -DestinationPath $destinationpath 
