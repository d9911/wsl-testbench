# WSL itself: commands in Linux and the options in .wslconfig. Loaded by testbench.ps1.

function Invoke-Linux([string[]]$Arguments, [switch]$AsRoot) {
    $target = @(if ($Distro) { '-d', $Distro }) + @(if ($AsRoot) { '-u', 'root' })
    & wsl.exe @target --cd $root -- @Arguments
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

# WSL stops by itself when nothing runs in it, and a USB device then has nowhere to go.
function Start-Keeper {
    $target = @(if ($Distro) { '-d', $Distro }) + '--exec', 'sleep', '86400'
    Start-Process -FilePath wsl.exe -ArgumentList $target -WindowStyle Hidden -PassThru
}

# Names of the installed distributions. Those of Docker have no use here.
function Get-Distros {
    $env:WSL_UTF8 = '1'
    foreach ($line in & wsl.exe --list --verbose) {
        # Older versions of WSL print two bytes for each letter.
        if ($line.Replace("`0", '') -match '^\s*(\*?)\s*(\S+)\s+(\S.*?)\s+([12])\s*$' -and $Matches[2] -notlike 'docker-desktop*') {
            [pscustomobject]@{ Name = $Matches[2]; Default = [bool]$Matches[1]; Wsl = [int]$Matches[4] }
        }
    }
}
