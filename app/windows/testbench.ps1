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
.\command\Start.cmd halljoy -Usb 3151:5030
.EXAMPLE
.\command\Start.cmd C:\Downloads\Tool.AppImage -NoUsb -Smoke 15 -Yes
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$App,
    [string]$Command,
    [string]$Entry,
    [string[]]$Packages,
    [string]$Usb,
    [switch]$NoUsb,
    [int]$Smoke = 0,
    [string]$Distro,
    [switch]$Yes
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Import-LocalizedData -BindingVariable T -BaseDirectory (Join-Path $PSScriptRoot 'lang') -FileName 'Strings.psd1'

function Confirm-Step([string]$Question) {
    if ($Yes) { return $true }
    (Read-Host "$Question (y/n)").Trim() -in 'y', 'yes', 'д', 'да'
}

function Invoke-Linux([string[]]$Arguments, [switch]$AsRoot) {
    $target = @(if ($Distro) { '-d', $Distro }) + @(if ($AsRoot) { '-u', 'root' })
    & wsl.exe @target --cd $root -- @Arguments
}

function Get-UsbDevices {
    $state = (& usbipd state) -join "`n" | ConvertFrom-Json
    foreach ($device in $state.Devices) {
        if (-not $device.BusId) { continue }
        $id = if ($device.InstanceId -match 'VID_([0-9A-F]{4})&PID_([0-9A-F]{4})') { "$($Matches[1]):$($Matches[2])".ToLower() } else { '' }
        [pscustomobject]@{ BusId = $device.BusId; Id = $id; Name = $device.Description
            Shared = [bool]$device.PersistedGuid; Attached = [bool]$device.ClientIPAddress }
    }
}

# Reads one [wsl2] option of .wslconfig. Returns '' when it is not set.
function Get-WslOption([string]$Name) {
    $file = Join-Path $env:USERPROFILE '.wslconfig'
    if (-not (Test-Path -LiteralPath $file)) { return '' }
    $section = ''
    $value = ''
    foreach ($line in [IO.File]::ReadAllLines($file)) {
        if ($line -match '^\s*\[(.+?)\]') { $section = $Matches[1] }
        elseif ($section -eq 'wsl2' -and $line -match '^\s*(\w+)\s*=\s*(.*?)\s*$' -and $Matches[1] -eq $Name) { $value = $Matches[2] }
    }
    $value
}

# Changes one [wsl2] option after a question. Keeps every other line and a copy of the file.
function Set-WslOption([string]$Name, [string]$Value, [string]$Reason) {
    Write-Host $Reason -ForegroundColor Yellow
    Write-Host "  .wslconfig: $Name=$Value"
    if (-not (Confirm-Step $T.ChangeWsl)) { throw $T.WslUnchanged }
    $file = Join-Path $env:USERPROFILE '.wslconfig'
    $lines = New-Object Collections.Generic.List[string]
    if (Test-Path -LiteralPath $file) {
        Copy-Item -LiteralPath $file "$file.$(Get-Date -Format 'yyyyMMdd-HHmmssfff').bak"
        $section = ''
        foreach ($line in [IO.File]::ReadAllLines($file)) {
            if ($line -match '^\s*\[(.+?)\]') { $section = $Matches[1] }
            elseif ($section -eq 'wsl2' -and $line -match '^\s*(\w+)\s*=' -and $Matches[1] -eq $Name) { continue }
            $lines.Add($line)
        }
    }
    $place = $lines.FindIndex([Predicate[string]] { param($line) $line -match '^\s*\[wsl2\]' })
    if ($place -lt 0) { $lines.Insert(0, '[wsl2]'); $place = 0 }
    $lines.Insert($place + 1, "$Name=$Value")
    [IO.File]::WriteAllLines($file, $lines.ToArray())
    & wsl.exe --shutdown
    Start-Sleep -Seconds 2
}

# Profiles: app\profiles\*.json are examples, app\profiles\local\*.json are yours and stay out of Git.
function Get-Profiles {
    $seen = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($folder in 'app\profiles\local', 'app\profiles') {
        $path = Join-Path $root $folder.Replace('\', [IO.Path]::DirectorySeparatorChar)
        if (-not (Test-Path -LiteralPath $path)) { continue }
        foreach ($file in Get-ChildItem -LiteralPath $path -Filter '*.json' -File | Sort-Object Name) {
            # Your profile replaces an example with the same name.
            if ($seen.Add($file.BaseName)) { $file }
        }
    }
}

function Read-Profile([string]$Name) {
    $file = Get-Profiles | Where-Object { $_.BaseName -eq $Name } | Select-Object -First 1
    if (-not $file) { throw ($T.NoProfile -f $Name) }
    Read-ProfileFile $file
}

function Read-ProfileFile([IO.FileInfo]$File) {
    $data = [IO.File]::ReadAllText($file.FullName) | ConvertFrom-Json
    $known = 'name', 'app', 'command', 'entry', 'args', 'report', 'usb', 'access', 'modules', 'packages', 'logs'
    $result = @{}
    foreach ($property in $data.PSObject.Properties) {
        if ($property.Name -notin $known) { throw ($T.UnknownKey -f $property.Name, $file.Name, ($known -join ', ')) }
        $result[$property.Name] = $property.Value
    }
    if (-not $result.ContainsKey('name')) {
        $result['name'] = if ($file.Name -eq 'testbench.json') { $file.Directory.Name } else { $file.BaseName }
    }
    if ($result['app']) {
        # Relative to the profile. A pattern such as build/*.AppImage means the newest match.
        $path = [IO.Path]::Combine($file.DirectoryName, $result['app'].Replace('\', [IO.Path]::DirectorySeparatorChar))
        $match = if (Test-Path -LiteralPath $path) { $path } else {
            Get-ChildItem -Path $path -File -ErrorAction SilentlyContinue |
                Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
        }
        if (-not $match) { throw ($T.NoFile -f $path) }
        $result['app'] = $match
    }
    $result
}

# A project brings its own testbench.json. It may come from someone else, so show it first.
function Read-Project([IO.FileInfo]$File) {
    $job = Read-ProfileFile $File
    Write-Host ($T.ProjectFile -f $File.FullName) -ForegroundColor Cyan
    foreach ($key in 'app', 'command', 'args', 'packages', 'modules', 'access') {
        if ($job[$key]) { Write-Host "  ${key}: $(@($job[$key]) -join ' ')" }
    }
    if (-not (Confirm-Step $T.RunProject)) { throw $T.Cancelled }
    $job
}

function Select-FileIn([string]$Folder) {
    $files = @(Get-ChildItem -LiteralPath $Folder -Recurse -Depth 3 -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '\.(AppImage|deb|rpm|tgz|tar\.\w+)$' -and $_.FullName -notmatch '[\\/](node_modules|\.git)[\\/]' } |
        Sort-Object LastWriteTime -Descending | Select-Object -First 20)
    if (-not $files) { throw ($T.EmptyFolder -f $Folder) }
    if ($files.Count -eq 1) { return $files[0].FullName }
    if ($Yes) { throw ($T.ManyFiles -f $files.Count, $Folder) }
    for ($i = 0; $i -lt $files.Count; $i++) {
        Write-Host ('{0,3}  {1:yyyy-MM-dd HH:mm}  {2}' -f ($i + 1), $files[$i].LastWriteTime, $files[$i].FullName.Substring($Folder.Length).TrimStart('\', '/'))
    }
    $answer = (Read-Host $T.ChooseFile).Trim()
    if (-not $answer) { $answer = '1' }
    if ($answer -notmatch '^\d+$' -or [int]$answer -lt 1 -or [int]$answer -gt $files.Count) { throw $T.NothingChosen }
    $files[[int]$answer - 1].FullName
}

# Turns what the user typed or dropped into a job.
function Resolve-App([string]$Text) {
    foreach ($base in (Get-Location).ProviderPath, $root) {
        $path = [IO.Path]::Combine($base, $Text)
        if (Test-Path -LiteralPath $path -PathType Container) {
            $path = (Resolve-Path -LiteralPath $path).ProviderPath
            $project = Join-Path $path 'testbench.json'
            if (Test-Path -LiteralPath $project) { return Read-Project (Get-Item -LiteralPath $project) }
            return @{ app = (Select-FileIn $path) }
        }
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            $file = Get-Item -LiteralPath $path
            if ($file.Extension -eq '.json') { return Read-Project $file }
            return @{ app = $file.FullName }
        }
    }
    if ($Text -match '^[\w.-]+$') { return Read-Profile $Text }
    throw ($T.NoFile -f $Text)
}

function ConvertTo-Shell([string]$Text) { "'" + $Text.Replace("'", "'\''") + "'" }

function Write-Job([hashtable]$Job, [string]$Path) {
    $lines = @('# Written by testbench.ps1. Read by app/linux/testbench.sh.')
    foreach ($key in 'name', 'app', 'command', 'entry', 'usb', 'proxy', 'offline') {
        $lines += "$key=" + (ConvertTo-Shell "$($Job[$key])")
    }
    foreach ($key in 'args', 'report', 'access', 'modules', 'packages', 'logs') {
        $lines += "$key=(" + ((@($Job[$key]) | Where-Object { $null -ne $_ } | ForEach-Object { ConvertTo-Shell "$_" }) -join ' ') + ')'
    }
    $lines += "smoke=$Smoke"
    [IO.File]::WriteAllText($Path, ($lines -join "`n") + "`n", (New-Object Text.UTF8Encoding $false))
}

function Select-App {
    $profiles = @(Get-Profiles)
    Write-Host $T.Title -ForegroundColor Cyan
    for ($i = 0; $i -lt $profiles.Count; $i++) { Write-Host ('{0,3}  {1}' -f ($i + 1), $profiles[$i].BaseName) }
    $answer = (Read-Host $T.ChooseApp).Trim().Trim('"')
    if ($answer -match '^\d+$' -and [int]$answer -ge 1 -and [int]$answer -le $profiles.Count) {
        return Read-Profile $profiles[[int]$answer - 1].BaseName
    }
    if (-not $answer) { throw $T.NothingChosen }
    Resolve-App $answer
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

$attached = $null
$keeper = $null
$guard = $null
$loader = $null
$code = 1
try {
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { throw $T.NoWsl }
    $job = if ($Command) { @{} }
        elseif (-not $App) { Select-App }
        else { Resolve-App $App.Trim('"') }
    if ($Command) { $job['command'] = $Command }
    if ($Entry) { $job['entry'] = $Entry }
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

    $run = 'build/runs/{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), $job['name']
    $folder = Join-Path $root $run
    $null = New-Item -ItemType Directory -Path $folder -Force
    Write-Job $job (Join-Path $folder 'job.sh')
    $script = 'app/linux/testbench.sh'

    # WSL stops by itself when nothing runs in it, and a USB device then has nowhere to go.
    $target = @(if ($Distro) { '-d', $Distro }) + '--exec', 'sleep', '86400'
    $keeper = Start-Process -FilePath wsl.exe -ArgumentList $target -WindowStyle Hidden -PassThru

    if ($device) {
        if ("$(Invoke-Linux @('bash', $script, 'port'))".Trim() -ne 'open') {
            if ((Get-WslOption 'networkingMode') -eq 'mirrored') { throw $T.PortClosed }
            Set-WslOption 'networkingMode' 'mirrored' $T.NeedMirrored
            $keeper = Start-Process -FilePath wsl.exe -ArgumentList $target -WindowStyle Hidden -PassThru
            Start-Sleep -Seconds 2
            if ("$(Invoke-Linux @('bash', $script, 'port'))".Trim() -ne 'open') { throw $T.PortClosed }
        }
    }
    $needs = "$(Invoke-Linux @('bash', $script, 'needs', "$run/job.sh"))".Trim()
    if ($needs) {
        Write-Host ($T.NeedPackages -f $needs) -ForegroundColor Yellow
        if (Confirm-Step $T.InstallPackages) {
            $job['packages'] = @($job['packages']) + ($needs -split '\s+')
            Write-Job $job (Join-Path $folder 'job.sh')
        }
    }
    $servers = "$(Invoke-Linux @('bash', $script, 'offline', "$run/job.sh"))".Trim()
    if ($servers) {
        Write-Host ($T.NoInternet -f $servers) -ForegroundColor Yellow
        if (Confirm-Step $T.UseWindows) {
            if ((Get-WslOption 'networkingMode') -ne 'mirrored') {
                Set-WslOption 'networkingMode' 'mirrored' $T.NeedMirroredNet
                $keeper = Start-Process -FilePath wsl.exe -ArgumentList $target -WindowStyle Hidden -PassThru
            }
            $portFile = Join-Path $folder 'port'
            $pass = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Owner {1} -PortFile "{2}" -Servers "{3}"' -f `
                (Join-Path $PSScriptRoot 'download.ps1'), $PID, $portFile, ($servers -replace '\s+', ',')
            $loader = Start-Process -FilePath powershell.exe -ArgumentList $pass -WindowStyle Hidden -PassThru
            for ($i = 0; $i -lt 100 -and -not ((Test-Path -LiteralPath $portFile) -and (Get-Item -LiteralPath $portFile).Length); $i++) { Start-Sleep -Milliseconds 200 }
            if (-not (Test-Path -LiteralPath $portFile)) { throw $T.LoaderFailed }
            $job['proxy'] = "http://127.0.0.1:$([IO.File]::ReadAllText($portFile))"
        } else { $job['offline'] = '1' }
        Write-Job $job (Join-Path $folder 'job.sh')
    }
    # WSL lets its Windows owner in as root, so no Linux password is needed.
    Invoke-Linux @('bash', $script, 'prepare', "$run/job.sh") -AsRoot
    if ($LASTEXITCODE -ne 0) { throw $T.PrepareFailed }
    if ($loader) { Stop-Process -Id $loader.Id -ErrorAction SilentlyContinue }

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
