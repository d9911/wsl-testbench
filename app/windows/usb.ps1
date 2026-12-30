# USB devices of Windows, read and passed on through usbipd. Loaded by testbench.ps1.

function Get-UsbDevices {
    $state = (& usbipd state) -join "`n" | ConvertFrom-Json
    foreach ($device in $state.Devices) {
        if (-not $device.BusId) { continue }
        $id = if ($device.InstanceId -match 'VID_([0-9A-F]{4})&PID_([0-9A-F]{4})') { "$($Matches[1]):$($Matches[2])".ToLower() } else { '' }
        [pscustomobject]@{ BusId = $device.BusId; Id = $id; Name = $device.Description
            Shared = [bool]$device.PersistedGuid; Attached = [bool]$device.ClientIPAddress }
    }
}

function Show-Usb([object[]]$Devices, [object[]]$Likely) {
    foreach ($device in $Devices) {
        $mark = if ($Likely -contains $device) { "   <- $($T.FromProfile)" } elseif ($device.Attached) { "   <- $($T.InLinux)" } else { '' }
        Write-Host ('{0,-6} {1,-10} {2}{3}' -f $device.BusId, $device.Id, $device.Name, $mark)
    }
}

# The devices of the profile or of -Usb: an ID such as 3151:5030 or a port such as 7-2.
function Get-WantedUsb([hashtable]$Job) {
    $wanted = @(@(if ($Usb) { $Usb } else { $Job['usb'] }) | Where-Object { $_ } | ForEach-Object { "$_" -split '[,\s]+' } |
        Where-Object { $_ } | ForEach-Object { $_.ToLower() })
    foreach ($id in $wanted) { if ($id -notmatch '^([0-9a-f]{4}:[0-9a-f]{4}|\d+-\d+)$') { throw ($T.BadUsbId -f $id) } }
    if ($NoUsb -or $Inspect -or $InstallTest -or (-not $wanted -and $Yes)) { return }
    if (Get-Command usbipd -ErrorAction SilentlyContinue) { Select-Usb $wanted }
    elseif ($wanted) { throw $T.NoUsbipd }
    else { Write-Host $T.NoUsbipdNote }
}

function Select-Usb([string[]]$Wanted) {
    $all = @(Get-UsbDevices)
    $likely = @($all | Where-Object { ($_.Id -and $_.Id -in $Wanted) -or $_.BusId -in $Wanted })
    if ($Yes) {
        # Two equal devices cannot be told apart by their ID. One of several may be absent:
        # a board has another ID in its boot mode.
        $equal = @($likely | Group-Object Id | Where-Object { $_.Count -gt 1 })
        if (-not $likely -or $equal) { throw ($T.UsbNotFound -f ($Wanted -join ', ')) }
        return $likely
    }
    Write-Host ''
    Show-Usb $all $likely
    $default = @($likely | ForEach-Object { $_.BusId }) -join ' '
    $answer = "$(Read-Host $(if ($default) { $T.ChooseUsbDefault -f $default } else { $T.ChooseUsb }))".Trim()
    if (-not $answer) { $answer = $default }
    if (-not $answer -or $answer -eq '0') { return }
    foreach ($port in $answer -split '[,\s]+') {
        $chosen = $all | Where-Object { $_.BusId -eq $port } | Select-Object -First 1
        if (-not $chosen) { throw ($T.UsbNotFound -f $port) }
        if (-not $chosen.Id) { throw ($T.UsbNoId -f $port) }
        $chosen
    }
}

# Linux must reach usbipd before a device leaves Windows.
function Open-UsbPort {
    if ("$(Invoke-Linux @('bash', $script, 'port'))".Trim() -eq 'open') { return }
    if ((Get-WslOption 'networkingMode') -eq 'mirrored') { throw $T.PortClosed }
    Set-WslOption 'networkingMode' 'mirrored' $T.NeedMirrored
    $script:keeper = Start-Keeper
    Start-Sleep -Seconds 2
    if ("$(Invoke-Linux @('bash', $script, 'port'))".Trim() -ne 'open') { throw $T.PortClosed }
}

function Open-UsbAccess([object[]]$Devices) {
    Write-Host ''
    Write-Host ($T.UsbWarning -f (@($Devices | ForEach-Object { $_.Name }) -join ', ')) -ForegroundColor Yellow
    Write-Host $T.UsbReturn -ForegroundColor Yellow
    if (-not (Confirm-Step $T.Continue)) { throw $T.Cancelled }
    foreach ($device in $Devices) {
        if (-not $device.Shared) {
            Write-Host $T.AdminOnce
            Start-Process -FilePath (Get-Command usbipd).Source -ArgumentList 'bind', '--busid', $device.BusId -Verb RunAs -Wait
        }
        if ($device.Attached) { & usbipd detach --busid $device.BusId; Start-Sleep -Seconds 1 }
    }
}

# Returns the ports that are in Linux now.
function Connect-Usb([object[]]$Devices) {
    foreach ($device in $Devices) {
        $attach = @('attach', '--wsl') + @(if ($Distro) { $Distro }) + '--busid', $device.BusId
        if ($Reattach) {
            # usbipd itself waits for the device and attaches it again after each reconnect.
            $script:helpers += Start-Process -FilePath (Get-Command usbipd).Source -ArgumentList ($attach + '--auto-attach') -WindowStyle Hidden -PassThru
        } else {
            & usbipd @attach | Out-Host
            if ($LASTEXITCODE -ne 0) { throw $T.AttachFailed }
        }
        $script:attached += $device.BusId
        $device.BusId
    }
    if ($Reattach) {
        $target = @(if ($Distro) { '-d', $Distro }) + '-u', 'root', '--cd', "`"$root`"", '--', 'bash', $script, 'follow', "$run/job.sh", $user
        $script:helpers += Start-Process -FilePath wsl.exe -ArgumentList $target -WindowStyle Hidden -PassThru
    }
}

function Disconnect-Usb([string[]]$Ports) {
    if ($Ports -and $KeepUsb) { Write-Host $T.UsbKept -ForegroundColor Yellow; return }
    foreach ($port in $Ports) {
        & usbipd detach --busid $port | Out-Host
        if ($LASTEXITCODE -eq 0) { Write-Host $T.UsbBack } else { Write-Host $T.UsbStuck -ForegroundColor Red }
    }
}

function Start-Guard([object[]]$Devices) {
    $watch = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Owner {1} -Keeper {2} -Job "{3}/job.sh"' -f `
        (Join-Path $PSScriptRoot 'cleanup.ps1'), $PID, $script:keeper.Id, $run
    if ($Devices -and -not $KeepUsb) { $watch += " -BusId $(@($Devices | ForEach-Object { $_.BusId }) -join ',')" }
    if ($Distro) { $watch += " -Distro `"$Distro`"" }
    Start-Process -FilePath powershell.exe -ArgumentList $watch -WindowStyle Hidden -PassThru
}
