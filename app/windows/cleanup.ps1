# Hidden helper of testbench.ps1. Waits for its window to close, then ends the
# application, collects logs and gives the USB device back to Windows.
param([int]$Owner, [int]$Keeper, [string]$Job, [string]$BusId, [string]$Distro)
Wait-Process -Id $Owner -ErrorAction SilentlyContinue
if ($BusId) { & usbipd detach --busid $BusId }
$target = @(if ($Distro) { '-d', $Distro })
& wsl.exe @target --cd (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) -- bash app/linux/testbench.sh stop $Job
Stop-Process -Id $Keeper -ErrorAction SilentlyContinue
