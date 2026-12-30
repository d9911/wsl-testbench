# USB devices of Windows, read through usbipd. Loaded by testbench.ps1.

function Get-UsbDevices {
    $state = (& usbipd state) -join "`n" | ConvertFrom-Json
    foreach ($device in $state.Devices) {
        if (-not $device.BusId) { continue }
        $id = if ($device.InstanceId -match 'VID_([0-9A-F]{4})&PID_([0-9A-F]{4})') { "$($Matches[1]):$($Matches[2])".ToLower() } else { '' }
        [pscustomobject]@{ BusId = $device.BusId; Id = $id; Name = $device.Description
            Shared = [bool]$device.PersistedGuid; Attached = [bool]$device.ClientIPAddress }
    }
}

function Select-Usb([string[]]$Wanted) {
    $devices = @(Get-UsbDevices)
    $likely = @($devices | Where-Object { $_.Id -and $_.Id -in $Wanted })
    if ($Yes) {
        if ($likely.Count -ne 1) { throw ($T.UsbNotFound -f ($Wanted -join ', ')) }
        return $likely[0]
    }
    Write-Host ''
    foreach ($device in $devices) {
        $mark = if ($likely -contains $device) { "   <- $($T.FromProfile)" } else { '' }
        Write-Host ('{0,-6} {1,-10} {2}{3}' -f $device.BusId, $device.Id, $device.Name, $mark)
    }
    $default = if ($likely.Count -eq 1) { $likely[0].BusId } else { '' }
    $question = if ($default) { $T.ChooseUsbDefault -f $default } else { $T.ChooseUsb }
    $answer = (Read-Host $question).Trim()
    if (-not $answer) { $answer = $default }
    if (-not $answer -or $answer -eq '0') { return $null }
    $chosen = $devices | Where-Object { $_.BusId -eq $answer } | Select-Object -First 1
    if (-not $chosen) { throw ($T.UsbNotFound -f $answer) }
    if (-not $chosen.Id) { throw ($T.UsbNoId -f $answer) }
    $chosen
}
