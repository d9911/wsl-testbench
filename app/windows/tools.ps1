# Commands that start no application, and links instead of files. Loaded by testbench.ps1.

function Get-OwnVersion { [IO.File]::ReadAllText([IO.Path]::Combine($root, 'app', 'VERSION')).Trim() }

# Commands that need no Linux. True: done, the exit code is set.
function Invoke-Tool([string[]]$Names) {
    $script:code = 0
    $text = if ($Names) { $Names[0] } else { '' }
    if ($Help) { Show-Help }
    elseif ($Version) { Write-Host "WSL Testbench $(Get-OwnVersion)" }
    elseif ($Update) { Show-Update }
    elseif ($Check) { Test-Computer }
    elseif ($Runs) { Show-Runs $text }
    elseif ($Report) { Save-Report $text }
    elseif ($New) { New-Project $text }
    elseif ($AddMenu -or $RemoveMenu) { Set-Menu }
    elseif ($ListUsb) {
        if (-not (Get-Command usbipd -ErrorAction SilentlyContinue)) { throw $T.NoUsbipd }
        Show-Usb @(Get-UsbDevices) @()
    } elseif ($Clean -and $KeepDays -gt 0) { Clear-Runs }
    else { $script:code = 1; return $false }
    $true
}

function Invoke-LinuxTool {
    if ($ListDistros) {
        foreach ($item in Get-Distros) { Write-Host ('{0} {1}  WSL {2}' -f $(if ($item.Default) { '*' } else { ' ' }), $item.Name, $item.Wsl) }
    } elseif ($Clean) { Clear-Runs }
    else { return $false }
    $script:code = 0
    $true
}

function Show-Help {
    foreach ($line in [IO.File]::ReadAllLines([IO.Path]::Combine($root, 'docs', 'OPTIONS.md'))) {
        if ($line -match '^\|[ -]+\|') { continue }
        if ($line -match '^\| (.+?) \| (.+?) \|$') { '  {0,-26} {1}' -f $Matches[1].Replace('`', ''), $Matches[2].Replace('`', '') | Write-Host }
        elseif ($line -match '^#+ (.+)') { Write-Host "`n$($Matches[1])" -ForegroundColor Cyan }
        elseif ($line) { Write-Host $line.Replace('`', '') }
    }
}

# Only asks GitHub for the number of the last version. Nothing is downloaded or replaced.
function Show-Update {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $address = if ($env:WSL_TESTBENCH_API) { $env:WSL_TESTBENCH_API } else { 'https://api.github.com/repos/d9911/wsl-testbench/releases/latest' }
    $last = (Invoke-RestMethod -Uri $address -UseBasicParsing -TimeoutSec 20).tag_name.TrimStart('v')
    if ([version]$last -gt [version](Get-OwnVersion)) {
        Write-Host ($T.UpdateFound -f $last, (Get-OwnVersion)) -ForegroundColor Yellow
        Write-Host 'https://github.com/d9911/wsl-testbench/releases/latest'
    } else { Write-Host ($T.UpdateNone -f (Get-OwnVersion)) }
}

# Writes a testbench.json for a project, with the newest package as a pattern.
function New-Project([string]$Folder) {
    $path = [IO.Path]::Combine((Get-Location).ProviderPath, $Folder)
    if (-not (Test-Path -LiteralPath $path -PathType Container)) { throw ($T.NoFile -f $path) }
    $path = (Resolve-Path -LiteralPath $path).ProviderPath
    $target = Join-Path $path 'testbench.json'
    if (Test-Path -LiteralPath $target) { throw ($T.FileExists -f $target) }
    $app = 'build/*.AppImage'
    $file = Get-LinuxFiles $path | Select-Object -First 1
    if ($file) {
        $relative = $file.FullName.Substring($path.TrimEnd('\', '/').Length + 1).Replace('\', '/')
        # The version in the name changes, the pattern stays.
        $app = $relative -replace '\d+(\.\d+)+', '*'
    }
    $text = @"
{
  "`$schema": "https://raw.githubusercontent.com/d9911/wsl-testbench/main/app/profiles/testbench.schema.json",
  "app": $($app | ConvertTo-Json),
  "smoke": 15
}
"@
    [IO.File]::WriteAllText($target, $text.Replace("`r`n", "`n") + "`n", (New-Object Text.UTF8Encoding $false))
    Write-Host ($T.Saved -f $target)
}

# "Test in Linux" in the menu of the right mouse button, for this user only.
function Set-Menu {
    $classes = 'Software\Classes'
    foreach ($place in 'SystemFileAssociations\.appimage', 'SystemFileAssociations\.deb', 'SystemFileAssociations\.rpm', 'Directory') {
        $name = "$classes\$place\shell\WslTestbench"
        if ($RemoveMenu) { [Microsoft.Win32.Registry]::CurrentUser.DeleteSubKeyTree($name, $false); continue }
        $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($name)
        $key.SetValue('', $T.MenuItem)
        $command = $key.CreateSubKey('command')
        $command.SetValue('', "`"$([IO.Path]::Combine($root, 'command', 'Start.cmd'))`" `"%1`"")
        $command.Close()
        $key.Close()
    }
    Write-Host $(if ($RemoveMenu) { $T.MenuRemoved } else { $T.MenuAdded })
}

# Downloads a package after a question and returns its path.
function Get-Download([string]$Address) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    # The progress bar of Windows PowerShell makes a download many times slower.
    $ProgressPreference = 'SilentlyContinue'
    $answer = Invoke-WebRequest -Uri $Address -Method Head -UseBasicParsing -TimeoutSec 30
    $size = "$(@($answer.Headers['Content-Length'])[0])"
    $name = [IO.Path]::GetFileName(([Uri]$Address).AbsolutePath) -replace '[^A-Za-z0-9._+-]', '-'
    if (-not $name) { throw ($T.NoFile -f $Address) }
    Write-Host $Address
    if (-not (Confirm-Step ($T.Download -f $name, $(if ($size) { '{0:N1} MB' -f ([int64]$size / 1MB) } else { '?' })))) { throw $T.Cancelled }
    $folder = [IO.Path]::Combine($root, 'build', 'downloads')
    $null = New-Item -ItemType Directory -Path $folder -Force
    $path = Join-Path $folder $name
    Invoke-WebRequest -Uri $Address -OutFile $path -UseBasicParsing
    if ($size -and (Get-Item -LiteralPath $path).Length -ne [int64]$size) { throw ($T.DownloadBroken -f $name) }
    $path
}
