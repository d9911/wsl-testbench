<#
.SYNOPSIS
Runs a Linux application in WSL from Windows, optionally with a real USB device.
.DESCRIPTION
The application is a file, a folder, a link, a testbench.json of a project, or the
name of a profile from app\profiles. Relative paths start at the current folder.
All options are described in docs\OPTIONS.md, also shown by -Help.
.EXAMPLE
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage
.EXAMPLE
.\command\Start.cmd ..\my-project\build -All -NoUsb -Smoke 15 -Yes
.EXAMPLE
.\command\Start.cmd halljoy -Usb 3151:5030
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)][string[]]$App,
    # What to start
    [string]$Command, [string]$Entry, [string]$Arguments, [string[]]$Packages, [string]$Sha256,
    [switch]$All, [string]$Only, [int]$Repeat = 1, [string]$Distro,
    # Around the application
    [switch]$Terminal, [string]$Variables, [string]$WorkFolder, [switch]$CleanHome, [string]$Language,
    [ValidateSet('', 'x11', 'wayland')][string]$Display, [switch]$Software, [switch]$NoNetwork, [switch]$NoDrives,
    # What counts as a success
    [int]$Smoke, [int]$Timeout, [string]$Expect, [string]$ExitCode, [switch]$Picture,
    # USB
    [string[]]$Usb, [switch]$NoUsb, [switch]$KeepUsb, [switch]$Reattach,
    # Packages without a start
    [switch]$Inspect, [switch]$InstallTest, [string]$Previous,
    # Everything else
    [switch]$Check, [switch]$Runs, [switch]$Report, [switch]$Clean, [int]$KeepDays, [switch]$New,
    [switch]$ListUsb, [switch]$ListDistros, [switch]$AddMenu, [switch]$RemoveMenu,
    [switch]$Update, [switch]$Version, [switch]$Help, [switch]$Yes
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$script = 'app/linux/testbench.sh'
$given = $PSBoundParameters
Import-LocalizedData -BindingVariable T -BaseDirectory (Join-Path $PSScriptRoot 'lang') -FileName 'Strings.psd1'
foreach ($part in 'wsl', 'usb', 'job', 'packages', 'runs', 'reports', 'check', 'tools') { . (Join-Path $PSScriptRoot "$part.ps1") }

function Confirm-Step([string]$Question) {
    if ($Yes) { return $true }
    "$(Read-Host "$Question (y/n)")".Trim() -in 'y', 'yes', 'д', 'да', 's', 'si', 'sí', 'j', 'ja', 'o', 'oui'
}

# Set by the first of several runs, so that a project is confirmed once for all of them.
if (-not (Test-Path variable:global:TestbenchTrusted)) { $global:TestbenchTrusted = $null }
$attached = @()
$keeper = $null
$guard = $null
$loader = $null
$helpers = @()
$code = 1
try {
    $apps = @($App | Where-Object { $_ } | ForEach-Object { $_.Trim('"') })
    # Everything without a name of its own lands in $App, a mistyped option too.
    foreach ($item in $apps) { if ($item -match '^-\w') { throw ($T.UnknownOption -f $item) } }
    if (Invoke-Tool $apps) { exit $code }
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { throw $T.NoWsl }
    if (Invoke-LinuxTool $apps) { exit $code }

    $cases = @(Get-Cases $apps)
    if ($cases.Count -gt 1) { Start-Several $cases; exit $code }
    if ($cases) { $apps = @($cases[0].App); $Only = $cases[0].Only; $Distro = $cases[0].Distro }
    $job = if ($Command) { @{} }
        elseif (-not $apps) { Select-App }
        else { Resolve-App $apps[0] }
    Set-JobOptions $job
    $devices = @(Get-WantedUsb $job)
    $job['usb'] = @($devices | ForEach-Object { $_.Id }) -join ' '

    if ((Get-WslOption 'guiApplications') -eq 'false') { Set-WslOption 'guiApplications' 'true' $T.NeedGui }
    $user = "$(Invoke-Linux @('id', '-un'))".Trim()
    if ($LASTEXITCODE -ne 0 -or -not $user) { throw $T.LinuxFailed }
    $run = New-RunFolder $job['name']
    $folder = Join-Path $root $run
    Write-Job $job (Join-Path $folder 'job.sh')
    Add-Recent $apps

    $keeper = Start-Keeper
    if ($devices) { Open-UsbPort }
    if (-not $InstallTest) {
        if (-not $Inspect) { $null = Add-Packages $job 'needs' }
        Install-Packages $job
        # Libraries are known only after unpacking, which may need a tool from above.
        if (-not $Inspect -and (Add-Packages $job 'libraries')) { Install-Packages $job }
    }
    if ($Inspect) {
        Invoke-Linux @('bash', $script, 'inspect', "$run/job.sh")
    } elseif ($InstallTest) {
        Invoke-Linux @('bash', $script, 'trial', "$run/job.sh") -AsRoot
    } else {
        if ($devices) { Open-UsbAccess $devices }
        # A separate hidden process cleans up even when this window is closed with the X button.
        $guard = Start-Guard $devices
        if ($devices) { $attached = @(Connect-Usb $devices) }
        Invoke-Linux @('bash', $script, 'grant', "$run/job.sh", $user) -AsRoot
        if ($LASTEXITCODE -ne 0) { throw $T.PrepareFailed }
        Invoke-Linux @('bash', $script, 'run', "$run/job.sh")
    }
    $code = $LASTEXITCODE
    Show-Comparison $folder
    Write-Host ($T.Saved -f $run.Replace('/', '\'))
} catch {
    $code = 1
    Write-Host $_.Exception.Message -ForegroundColor Red
} finally {
    foreach ($process in $helpers) { if ($process -and -not $process.HasExited) { Stop-Process -Id $process.Id -ErrorAction SilentlyContinue } }
    Disconnect-Usb $attached
    foreach ($process in $loader, $guard, $keeper) {
        if ($process -and -not $process.HasExited) { Stop-Process -Id $process.Id -ErrorAction SilentlyContinue }
    }
}
exit $code
