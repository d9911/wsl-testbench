# Linux packages that an application lacks. Loaded by testbench.ps1.

# Asks about the packages that a step of testbench.sh names. True: they were added to the job.
function Add-Packages([hashtable]$Job, [string]$Step) {
    $names = "$(Invoke-Linux @('bash', $script, $Step, "$run/job.sh"))".Trim()
    if (-not $names) { return $false }
    Write-Host ($T.NeedPackages -f $names) -ForegroundColor Yellow
    if (-not (Confirm-Step $T.InstallPackages)) { return $false }
    $Job['packages'] = @($Job['packages']) + ($names -split '\s+')
    Write-Job $Job (Join-Path $folder 'job.sh')
    $true
}

function Install-Packages([hashtable]$Job) {
    $servers = if ($Job['offline']) { '' } else { "$(Invoke-Linux @('bash', $script, 'offline', "$run/job.sh"))".Trim() }
    if ($servers) {
        Write-Host ($T.NoInternet -f $servers) -ForegroundColor Yellow
        if (Confirm-Step $T.UseWindows) { $Job['proxy'] = Start-Loader $servers } else { $Job['offline'] = '1' }
        Write-Job $Job (Join-Path $folder 'job.sh')
    }
    # WSL lets its Windows owner in as root, so no Linux password is needed.
    Invoke-Linux @('bash', $script, 'prepare', "$run/job.sh") -AsRoot
    if ($LASTEXITCODE -ne 0) { throw $T.PrepareFailed }
    if ($script:loader) { Stop-Process -Id $script:loader.Id -ErrorAction SilentlyContinue }
}

# Starts the download through Windows and returns its address for apt.
function Start-Loader([string]$Servers) {
    if ((Get-WslOption 'networkingMode') -ne 'mirrored') {
        $null = Set-WslOption 'networkingMode' 'mirrored' $T.NeedMirroredNet
        $script:keeper = Start-Keeper
    }
    $portFile = Join-Path $folder 'port'
    if (Test-Path -LiteralPath $portFile) { Remove-Item -LiteralPath $portFile }
    $pass = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Owner {1} -PortFile "{2}" -Servers "{3}"' -f `
        (Join-Path $PSScriptRoot 'download.ps1'), $PID, $portFile, ($Servers -replace '\s+', ',')
    $script:loader = Start-Process -FilePath powershell.exe -ArgumentList $pass -WindowStyle Hidden -PassThru
    for ($i = 0; $i -lt 100 -and -not ((Test-Path -LiteralPath $portFile) -and (Get-Item -LiteralPath $portFile).Length); $i++) { Start-Sleep -Milliseconds 200 }
    if (-not (Test-Path -LiteralPath $portFile)) { throw $T.LoaderFailed }
    "http://127.0.0.1:$([IO.File]::ReadAllText($portFile))"
}
