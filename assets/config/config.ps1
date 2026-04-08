param (
    [Parameter(Mandatory = $true)]
    [string]$username
)

. (Resolve-Path -Path "$PSScriptRoot\..\..\functions\vboxFunctions.ps1")

$exeName = "VBoxManage.exe"
$exeDirectory = "$env:ProgramFiles\Oracle\VirtualBox"
$exePath = "$exeDirectory\$exeName"

$vms = & $exePath list vms
$vmsString = $vms -join "`n"

if ($vmsString -notmatch $username) {
    importOVA -userID $username
    addSharedFolder -vmname $username
    addNetworkAdapter -vmname $username
    prepareVMEnvironment -vmname $username
} else {
    Write-Host "[-] Trader already joined: $username"
}