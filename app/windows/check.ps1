# -Check: looks at the computer and says what to fix. Changes nothing. Loaded by testbench.ps1.

function Write-Check([string]$State, [string]$Name, [string]$Value, [string]$Advice) {
    $color = switch ($State) { 'OK' { 'Green' } 'WARN' { 'Yellow' } default { 'Red' } }
    Write-Host ('{0,-5} {1,-22} {2}' -f $State, $Name, $Value) -ForegroundColor $color
    if ($State -ne 'OK' -and $Advice) { Write-Host "      $Advice" }
    if ($State -eq 'FAIL') { $script:code = 1 }
}

function Test-Computer {
    $script:code = 0
    $build = [Environment]::OSVersion.Version.Build
    Write-Check $(if ($build -ge 22000 -or $PSVersionTable.PSVersion.Major -gt 5) { 'OK' } else { 'WARN' }) 'Windows' $build $T.OldWindows
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { Write-Check 'FAIL' 'WSL' '' $T.NoWsl; return }
    $distros = @(Get-Distros)
    if (-not $distros) { Write-Check 'FAIL' 'WSL' '' $T.NoDistro; return }
    $used = if ($Distro) { $distros | Where-Object { $_.Name -eq $Distro } } else { $distros | Where-Object { $_.Default } }
    if (-not $used) { Write-Check 'FAIL' 'WSL' $Distro ($T.NoSuchDistro -f (@($distros | ForEach-Object { $_.Name }) -join ', ')); return }
    Write-Check $(if ($used.Wsl -eq 2) { 'OK' } else { 'FAIL' }) 'WSL 2' $used.Name "wsl --set-version $($used.Name) 2"
    $facts = @{}
    foreach ($line in Invoke-Linux @('bash', $script, 'facts')) { if ($line -match '^(\w+)=(.*)$') { $facts[$Matches[1]] = $Matches[2].Trim() } }
    if (-not $facts.Count) { Write-Check 'FAIL' 'Linux' '' $T.LinuxFailed; return }
    $yes = { param($Name) if ($facts[$Name] -eq 'yes') { 'OK' } else { 'WARN' } }
    Write-Check 'OK' 'Linux' "$($facts['distribution']), glibc $($facts['glibc']), $($facts['processor'])"
    Write-Check $(if ($facts['manager']) { 'OK' } else { 'WARN' }) $T.CheckManager $facts['manager'] $T.AdviceManager
    if ($facts.ContainsKey('packages')) { Write-Check (& $yes 'packages') $T.CheckServers $facts['packages'] $T.AdviceServers }
    Write-Check $(if ($facts['screen'] -eq 'yes') { 'OK' } else { 'FAIL' }) $T.CheckScreen $facts['screen'] $(
        if ((Get-WslOption 'guiApplications') -eq 'false') { $T.NeedGui } else { 'wsl --update; wsl --shutdown' })
    Write-Check (& $yes 'graphics') $T.CheckGraphics $facts['graphics'] $T.AdviceGraphics
    Write-Check (& $yes 'sound') $T.CheckSound $facts['sound'] 'wsl --update'
    Write-Check (& $yes 'fuse') 'FUSE' $facts['fuse'] $T.AdviceFuse
    Write-Check (& $yes 'view') $T.CheckView $facts['view'] $T.AdviceView
    Write-Check (& $yes 'systemd') 'systemd' $facts['systemd'] $T.AdviceSystemd
    Write-Check $(if ([int]$facts['freeMb'] -ge 2048) { 'OK' } else { 'WARN' }) $T.CheckDisk "$($facts['freeMb']) MB" $T.AdviceDisk
    Write-Check $(if ([int]$facts['memoryMb'] -ge 2048) { 'OK' } else { 'WARN' }) $T.CheckMemory "$($facts['memoryMb']) MB" $T.AdviceMemory
    if (Get-Command usbipd -ErrorAction SilentlyContinue) {
        Write-Check 'OK' 'usbipd' "$(& usbipd --version)".Trim()
        Write-Check $(if ($facts['port'] -eq 'open') { 'OK' } else { 'WARN' }) $T.CheckPort "$($facts['port']), $($facts['network'])" $T.NeedMirrored
        Write-Check (& $yes 'usb') $T.CheckUsbModule $facts['usb'] 'wsl --update'
    } else { Write-Check 'WARN' 'usbipd' '' $T.NoUsbipd }
}
