# Hidden helper of testbench.ps1. Waits for its window to close, then ends the
# application, collects logs and gives the USB devices back to Windows.
param([int]$Owner, [int]$Keeper, [string]$Job, [string]$BusId, [string]$Distro)
Wait-Process -Id $Owner -ErrorAction SilentlyContinue
foreach ($port in $BusId -split ',' | Where-Object { $_ }) {
    # With -Reattach a process of usbipd would take the device to Linux again.
    Get-CimInstance Win32_Process -Filter "Name = 'usbipd.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -like "*--busid $port --auto-attach*" } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -ErrorAction SilentlyContinue }
    & usbipd detach --busid $port
}
$target = @(if ($Distro) { '-d', $Distro })
& wsl.exe @target --cd (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) -- bash app/linux/testbench.sh stop $Job
Stop-Process -Id $Keeper -ErrorAction SilentlyContinue
