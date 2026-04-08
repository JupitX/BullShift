$dataID = "METATRADER DATAID" # CHANGEME

$exeName = "terminal.exe"
$configName = "config.ini"
$scriptName = "clientSocket.py"

$exeDirectory = "${env:ProgramFiles(x86)}\VT Markets MetaTrader 4"
$configDirectory = "$env:APPDATA\MetaQuotes\Terminal\$dataID\config"

$exePath = "$exeDirectory\$exeName"
$configPath = "$configDirectory\$configName"

& $exePath $configPath