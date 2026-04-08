function importOVA {
    param (
        [Parameter(Mandatory = $true)]
        [string]$userID
    )

    $exeName = "VBoxManage.exe"
    $ovaName = "MT4Template.ova"

    $exeDirectory = "$env:ProgramFiles\Oracle\VirtualBox"
    $ovaDirectory = Resolve-Path -Path "$PSScriptRoot\..\assets\packages"
    $vmsDirectory = "$env:USERPROFILE\VirtualBox VMs"

    $exePath = "$exeDirectory\$exeName"
    $ovaPath = "$ovaDirectory\$ovaName"
    $vmPath = "$vmsDirectory\Trading"

    Write-Host "[!] Importing OVA $ovaName : $vmPath"
    & $exePath import $ovaPath --vsys=0 --vmname $userID --basefolder $vmPath --group="/MT4" --memory=4096 --cpus=2 --description="Metatrader 4 Trafing machine for user $userID" --eula=accept | Out-Null
    Write-Host "[+] OVA Imported: $vmPath"
}

function addSharedFolder {
    param (
        [Parameter(Mandatory = $true)]
        [string]$vmname
    )

    $exeName = "VBoxManage.exe"
    $SFName = "SF_Config"

    $exeDirectory = "$env:ProgramFiles\Oracle\VirtualBox"
    $confDirectory = Resolve-Path -Path "$PSScriptRoot\..\assets\shared"

    $exePath = "$exeDirectory\$exeName"

    Write-Host "[!] Adding shared folder: $SFName"
    & $exePath sharedfolder add $vmname --name "$SFName" --hostpath $confDirectory --automount
    Write-Host "[+] Shared folder $SFName added"
}

function createNetwork {
    param (
        [Parameter(Mandatory = $true)]
        [string]$netname,
        [Parameter(Mandatory = $true)]
        [string]$network
    )

    $exeName = "VBoxManage.exe"
    $exeDirectory = "$env:ProgramFiles\Oracle\VirtualBox"
    $exePath = "$exeDirectory\$exeName"

    $natnets = & $exePath list natnets

    if ($natnets -match "Name:.*$netname") {
        Write-Host "[!] Natnetwork already exists: $netname"
    } else {
        Write-Host "[!] Creating network: $netname"

        try {
            & $exePath natnetwork add --enable --netname $netname --network $network --dhcp=off
            Write-Host "[+] Network created: $netname"
        } catch {
            Write-Host "[-] Unexpected error: $($_.Exception.Message)"
        }
    }
}

function createAdapters {
    $netNames = @("BotNetwork", "ServerNetwork")
    $networks = @("10.10.0.0/24", "172.22.16.0/24")

    For ($net = 0; $net -lt $netNames.Count; $net++) {
        $netName = $netNames[$net]
        $network = $networks[$net]

        createNetwork -netname $netName -network $network
    }
}

function addNetworkAdapter {
    param (
        [Parameter(Mandatory = $true)]
        [string]$vmname
    )

    $exeName = "VBoxManage.exe"
    $exeDirectory = "$env:ProgramFiles\Oracle\VirtualBox"
    $exePath = "$exeDirectory\$exeName"

    $netName = "BotNetwork"

    Write-Host "[!] Changing network to: $netName"
    & $exePath modifyvm $vmname --nic1 natnetwork --natnet1 $netName
    Write-Host "[+] Network changed to: $netName"
}

function prepareVMEnvironment {
    param (
        [Parameter(Mandatory = $true)]
        [string]$vmname
    )

    $exeName = "VBoxManage.exe"
    $exeDirectory = "$env:ProgramFiles\Oracle\VirtualBox"
    $exePath = "$exeDirectory\$exeName"

    $socketName = "socket.ex4"
    $configName = "$vmname.ini"
    $flagFile = "done.txt"

    $socketPath = Resolve-Path "$PSScriptRoot\..\mql\$socketName"
    $configPath = Resolve-Path "$PSScriptRoot\..\assets\accounts\$configName"
    $sharedPath = Resolve-Path "$PSScriptRoot\..\assets\shared"

    Copy-Item -Path $socketPath -Destination $sharedPath
    Write-Host "[+] Config file $socketName copied to: $sharedPath"

    Copy-Item -Path $configPath -Destination $sharedPath
    Write-Host "[+] Config file $configName copied to: $sharedPath"

    & $exePath startvm $vmname
    Write-Host "[!] Waiting for flag file..."

    while (-not (Test-Path "$sharedPath\$flagFile")) {
        Start-Sleep -Milliseconds 500
    }
    Write-Host "[!] Flag found..."
    Start-Sleep -Seconds 1
    Remove-Item -Path "$sharedPath\*" -Recurse -Force
    Write-Host "[+] Shared folder cleaned"
    
}