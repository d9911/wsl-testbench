<#
.SYNOPSIS
Runs a Linux application in WSL from Windows, optionally with a real USB device.
.DESCRIPTION
The application is a file, a folder, a testbench.json of a project, or the name
of a profile from app\profiles. Relative paths start at the current folder.
.EXAMPLE
.\command\Start.cmd C:\Downloads\Tool-x86_64.AppImage
.EXAMPLE
.\command\Start.cmd ..\my-project
.EXAMPLE
.\command\Start.cmd ..\my-project\build -All -NoUsb -Smoke 15 -Yes
.EXAMPLE
.\command\Start.cmd C:\Downloads\htop.deb -Terminal
.EXAMPLE
.\command\Start.cmd -Clean
.EXAMPLE
.\command\Start.cmd halljoy -Usb 3151:5030
.EXAMPLE
.\command\Start.cmd C:\Downloads\Tool.AppImage -NoUsb -Smoke 15 -Yes
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)][string[]]$App,
    [string]$Command,
    [string]$Entry,
    [string[]]$Packages,
    [string]$Usb,
    [switch]$NoUsb,
    [int]$Smoke = 0,
    [string]$Distro,
    [switch]$All,
    [switch]$Terminal,
    [switch]$Clean,
    [switch]$Yes
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Import-LocalizedData -BindingVariable T -BaseDirectory (Join-Path $PSScriptRoot 'lang') -FileName 'Strings.psd1'
foreach ($part in 'wsl', 'usb', 'job', 'packages', 'runs') { . (Join-Path $PSScriptRoot "$part.ps1") }

function Confirm-Step([string]$Question) {
    if ($Yes) { return $true }
    (Read-Host "$Question (y/n)").Trim() -in 'y', 'yes', 'д', 'да'
}

$attached = $null
$keeper = $null
$guard = $null
$loader = $null
$code = 1
try {
    $apps = @($App | Where-Object { $_ } | ForEach-Object { $_.Trim('"') })
    # Everything without a name of its own lands in $App, a mistyped option too.
    foreach ($item in $apps) { if ($item -match '^-\w') { throw ($T.UnknownOption -f $item) } }
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { throw $T.NoWsl }
    if ($Clean) { Clear-Runs; exit 0 }
    if ($All) { $apps = @($apps | ForEach-Object { Get-FilesOf $_ }) }
    if ($apps.Count -gt 1) {
        $options = @{}
        foreach ($key in $PSBoundParameters.Keys) { if ($key -notin 'App', 'All') { $options[$key] = $PSBoundParameters[$key] } }
        Start-Several $apps $options
        exit $code
    }
    $job = if ($Command) { @{} }
        elseif (-not $apps) { Select-App }
        else { Resolve-App $apps[0] }
    if ($Command) { $job['command'] = $Command }
    if ($Entry) { $job['entry'] = $Entry }
    $job['terminal'] = if ($Terminal -or $job['terminal']) { '1' } else { '' }
    if ($Packages) { $job['packages'] = @($job['packages']) + ($Packages -split '[,\s]+' | Where-Object { $_ }) }
    if (-not $job['app'] -and -not $job['command']) { throw $T.NothingChosen }
    if (-not $job['name']) { $job['name'] = if ($job['app']) { [IO.Path]::GetFileName($job['app']) -replace '(\.pkg)?(\.tar)?\.[A-Za-z0-9]+$' } else { 'command' } }
    # The name becomes a folder name in Windows and in Linux.
    $job['name'] = ($job['name'] -replace '[^A-Za-z0-9._-]', '-').Trim('.', '-')
    if (-not $job['name']) { $job['name'] = 'app' }

    $wanted = @(if ($Usb) { $Usb } else { $job['usb'] }) | Where-Object { $_ } | ForEach-Object { "$_".ToLower() }
    foreach ($id in $wanted) { if ($id -notmatch '^[0-9a-f]{4}:[0-9a-f]{4}$') { throw ($T.BadUsbId -f $id) } }
    $device = $null
    if (-not $NoUsb -and ($wanted -or -not $Yes)) {
        if (Get-Command usbipd -ErrorAction SilentlyContinue) { $device = Select-Usb @($wanted) }
        elseif ($wanted) { throw $T.NoUsbipd }
        else { Write-Host $T.NoUsbipdNote }
    }
    $job['usb'] = if ($device) { $device.Id } else { '' }

    if ((Get-WslOption 'guiApplications') -eq 'false') { Set-WslOption 'guiApplications' 'true' $T.NeedGui }
    $user = "$(Invoke-Linux @('id', '-un'))".Trim()
    if ($LASTEXITCODE -ne 0 -or -not $user) { throw $T.LinuxFailed }

    do {
        $run = 'build/runs/{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), $job['name']
        $folder = Join-Path $root $run
        $taken = Test-Path -LiteralPath $folder
        if ($taken) { Start-Sleep -Seconds 1 }
    } while ($taken)
    $null = New-Item -ItemType Directory -Path $folder -Force
    Write-Job $job (Join-Path $folder 'job.sh')
    $script = 'app/linux/testbench.sh'

    $keeper = Start-Keeper

    if ($device) {
        if ("$(Invoke-Linux @('bash', $script, 'port'))".Trim() -ne 'open') {
            if ((Get-WslOption 'networkingMode') -eq 'mirrored') { throw $T.PortClosed }
            Set-WslOption 'networkingMode' 'mirrored' $T.NeedMirrored
            $keeper = Start-Keeper
            Start-Sleep -Seconds 2
            if ("$(Invoke-Linux @('bash', $script, 'port'))".Trim() -ne 'open') { throw $T.PortClosed }
        }
    }
    $null = Add-Packages $job 'needs'
    Install-Packages $job
    # The libraries of an RPM or an archive are known only after unpacking, which may need a tool from above.
    if (Add-Packages $job 'libraries') { Install-Packages $job }

    if ($device) {
        Write-Host ''
        Write-Host ($T.UsbWarning -f $device.Name) -ForegroundColor Yellow
        Write-Host $T.UsbReturn -ForegroundColor Yellow
        if (-not (Confirm-Step $T.Continue)) { throw $T.Cancelled }
        if (-not $device.Shared) {
            Write-Host $T.AdminOnce
            Start-Process -FilePath (Get-Command usbipd).Source -ArgumentList 'bind', '--busid', $device.BusId -Verb RunAs -Wait
        }
        if ($device.Attached) { & usbipd detach --busid $device.BusId; Start-Sleep -Seconds 1 }
    }
    # A separate hidden process cleans up even when this window is closed with the X button.
    $watch = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Owner {1} -Keeper {2} -Job "{3}/job.sh"' -f `
        (Join-Path $PSScriptRoot 'cleanup.ps1'), $PID, $keeper.Id, $run
    if ($device) { $watch += " -BusId $($device.BusId)" }
    if ($Distro) { $watch += " -Distro `"$Distro`"" }
    $guard = Start-Process -FilePath powershell.exe -ArgumentList $watch -WindowStyle Hidden -PassThru
    if ($device) {
        $attach = @('attach', '--wsl') + @(if ($Distro) { $Distro }) + '--busid', $device.BusId
        & usbipd @attach
        if ($LASTEXITCODE -ne 0) { throw $T.AttachFailed }
        $attached = $device.BusId
    }
    Invoke-Linux @('bash', $script, 'grant', "$run/job.sh", $user) -AsRoot
    if ($LASTEXITCODE -ne 0) { throw $T.PrepareFailed }
    Invoke-Linux @('bash', $script, 'run', "$run/job.sh")
    $code = $LASTEXITCODE
    Write-Host ($T.Saved -f $run.Replace('/', '\'))
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
} finally {
    if ($attached) {
        & usbipd detach --busid $attached
        if ($LASTEXITCODE -eq 0) { Write-Host $T.UsbBack } else { Write-Host $T.UsbStuck -ForegroundColor Red }
    }
    foreach ($process in $loader, $guard, $keeper) {
        if ($process -and -not $process.HasExited) { Stop-Process -Id $process.Id -ErrorAction SilentlyContinue }
    }
}
exit $code
