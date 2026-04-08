$dataID = "METATRADER DATAID" # CHANGEME

$srcDataDirectory = (Get-WmiObject -Class Win32_LogicalDisk -Filter "DriveType=4").DeviceID
$srcConfigName = (Get-ChildItem -Path "$srcDataDirectory\*.ini").Name
$srcSocketName = (Get-ChildItem -Path "$srcDataDirectory\*.ex4").Name

$srcConfigPath = "$srcDataDirectory\$srcConfigName"
$srcSocketPath = "$srcDataDirectory\$srcSocketName"

$dstConfigName = "config.ini"
$dstSocketName = "socket.ex4"
$flagFileName = "done.txt"

$dstDataDirectory = "$env:APPDATA\MetaQuotes\Terminal\$dataID"
$dstConfigDirectory = "$dstDataDirectory\config"
$dstSocketDirectory = "$dstDataDirectory\MQL4\Experts"

$dstConfigPath = "$dstConfigDirectory\$dstConfigName"
$dstSocketPath = "$dstSocketDirectory\$dstSocketName"
$dstFlagPath = "$srcDataDirectory\$flagFileName"

Copy-Item -Path $srcConfigPath -Destination $dstConfigPath
Copy-Item -Path $srcSocketPath -Destination $dstSocketPath
Unregister-ScheduledTask -TaskPath '\Microsoft\Bot\' -TaskName 'PrepareMT4' -Confirm:$false

Write-Output "$dstConfigPath`n$dstSocketPath" > $dstFlagPath

# NO SE EJECUTA EL SCRIPT