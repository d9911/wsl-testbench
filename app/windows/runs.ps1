# Folders of the runs, several runs in a row, and cleaning. Loaded by testbench.ps1.

function Get-RunFolders {
    $path = [IO.Path]::Combine($root, 'build', 'runs')
    if (Test-Path -LiteralPath $path) {
        Get-ChildItem -LiteralPath $path -Directory | Where-Object { $_.Name -match '^\d{8}-\d{6}-' } | Sort-Object Name
    }
}

function New-RunFolder([string]$Name) {
    while ($true) {
        $run = 'build/runs/{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), $Name
        $path = Join-Path $root $run
        if (-not (Test-Path -LiteralPath $path)) { break }
        Start-Sleep -Seconds 1
    }
    $null = New-Item -ItemType Directory -Path $path -Force
    $run
}

function Read-Result([string]$Folder) {
    $file = Join-Path $Folder 'result.json'
    if (Test-Path -LiteralPath $file) { [IO.File]::ReadAllText($file) | ConvertFrom-Json }
}

# A field that older versions did not write is empty.
function Get-Field([object]$Data, [string]$Name) {
    if ($Data -and $Data.PSObject.Properties[$Name]) { $Data.$Name }
}

# Every start that the command line asks for: files, distributions, checks of a project, repeats.
function Get-Cases([string[]]$Names) {
    if ($All) { $Names = @($Names | ForEach-Object { Get-FilesOf $_ }) }
    if ($Command -and -not $Names) { $Names = @('') }
    $systems = @($Distro -split ',' | Where-Object { $_ })
    if (-not $systems) { $systems = @('') }
    foreach ($name in $Names) {
        $checks = @(if ($Only) { $Only } elseif ($name) { Get-CheckNames $name })
        if (-not $checks) { $checks = @('') }
        foreach ($system in $systems) {
            foreach ($one in $checks) {
                for ($i = 1; $i -le [Math]::Max(1, $Repeat); $i++) {
                    $label = @($(if ($name) { [IO.Path]::GetFileName($name.TrimEnd('\', '/')) } else { $Command }), $one,
                        $(if ($systems.Count -gt 1) { $system }), $(if ($Repeat -gt 1) { "#$i" })) | Where-Object { $_ }
                    [pscustomobject]@{ App = $name; Only = $one; Distro = $system; Label = $label -join ', ' }
                }
            }
        }
    }
}

# Names of "checks" in the testbench.json of a project. The project is confirmed once for all of them.
function Get-CheckNames([string]$Text) {
    $path = [IO.Path]::Combine((Get-Location).ProviderPath, $Text)
    if (Test-Path -LiteralPath $path -PathType Container) { $path = Join-Path $path 'testbench.json' }
    if ($path -notlike '*.json' -or -not (Test-Path -LiteralPath $path)) { return }
    $file = Get-Item -LiteralPath $path
    $checks = @(Get-Field ([IO.File]::ReadAllText($file.FullName) | ConvertFrom-Json) 'checks' | Where-Object { $_ })
    if (-not $checks) { return }
    foreach ($one in $checks) { if (-not (Get-Field $one 'name')) { throw $T.CheckName } }
    Write-Host ($T.ProjectFile -f $file.FullName) -ForegroundColor Cyan
    Write-Host ([IO.File]::ReadAllText($file.FullName))
    if (-not (Confirm-Step $T.RunProject)) { throw $T.Cancelled }
    $global:TestbenchTrusted = $file.FullName
    $checks | ForEach-Object { $_.name }
}

# Runs one after another and ends with a table and reports. Sets the exit code.
# The output is not captured: an application may need the real console.
function Start-Several([object[]]$Cases) {
    $options = @{}
    foreach ($key in $given.Keys) { if ($key -notin 'App', 'All', 'Only', 'Distro', 'Repeat') { $options[$key] = $given[$key] } }
    $rows = @()
    foreach ($case in $Cases) {
        Write-Host ''
        Write-Host "[$($rows.Count + 1)/$($Cases.Count)] $($case.Label)" -ForegroundColor Cyan
        $before = @(Get-RunFolders | ForEach-Object { $_.Name })
        $one = @{} + $options
        foreach ($key in 'App', 'Only', 'Distro') { if ($case.$key) { $one[$key] = $case.$key } }
        & (Join-Path $PSScriptRoot 'testbench.ps1') @one
        $passed = $LASTEXITCODE -eq 0
        $new = Get-RunFolders | Where-Object { $_.Name -notin $before } | Select-Object -Last 1
        $data = if ($new) { Read-Result $new.FullName }
        $row = [pscustomobject]@{ Label = $case.Label; Result = $(if ($passed) { 'PASS' } else { 'FAIL' }); Reason = ''; Folder = $(if ($new) { $new.Name }); Data = $data }
        if ($data) { $row.Reason = if ($data.reason) { $data.reason } elseif (-not $passed) { "exit $($data.exit)" } else { '' } }
        elseif (-not $passed) { $row.Reason = $T.NotStarted }
        $rows += $row
    }
    $global:TestbenchTrusted = $null
    Write-Host ''
    foreach ($row in $rows) {
        Write-Host ('{0}  {1}  {2}' -f $row.Result, $row.Label, $row.Reason).TrimEnd() -ForegroundColor $(if ($row.Result -eq 'PASS') { 'Green' } else { 'Red' })
    }
    $path = Join-Path $root (New-RunFolder 'report')
    Write-HtmlReport $rows (Join-Path $path 'index.html')
    Write-JUnit $rows (Join-Path $path 'junit.xml')
    Write-Host ($T.Saved -f (Join-Path $path 'index.html').Substring($root.Length + 1))
    $script:code = [int](@($rows | Where-Object { $_.Result -ne 'PASS' }).Count -gt 0)
}

# One line about the last run of the same application.
function Show-Comparison([string]$Folder) {
    $now = Read-Result $Folder
    if (-not $now) { return }
    $name = (Split-Path -Leaf $Folder).Substring(16)
    $last = Get-RunFolders | Where-Object { $_.Name.Substring(16) -eq $name -and $_.Name -lt (Split-Path -Leaf $Folder) } | Select-Object -Last 1
    $old = if ($last) { Read-Result $last.FullName }
    if (-not $old) { return }
    $facts = @($old.result, "$($old.seconds) s")
    if (Get-Field $old 'memoryMb') { $facts += "$($old.memoryMb) MB" }
    if ((Get-Field $old 'sha256') -ne (Get-Field $now 'sha256')) { $facts += $T.OtherFile }
    Write-Host ($T.LastTime -f ($facts -join ', '))
}

# Deletes the results of earlier runs and the copies of packages in Linux, after a question.
# With -KeepDays only old results are deleted.
function Clear-Runs {
    $folders = @(Get-RunFolders)
    if ($KeepDays -gt 0) {
        $limit = (Get-Date).AddDays(-$KeepDays).ToString('yyyyMMdd-HHmmss')
        $folders = @($folders | Where-Object { $_.Name.Substring(0, 15) -lt $limit })
    }
    $size = 0
    foreach ($item in $folders) { foreach ($file in Get-ChildItem -LiteralPath $item.FullName -Recurse -File -Force) { $size += $file.Length } }
    Write-Host ($T.CleanRuns -f $folders.Count, ($size / 1MB))
    $copies = '0'
    if ($KeepDays -le 0) {
        $copies = "$(Invoke-Linux @('bash', $script, 'space'))".Trim()
        if ($LASTEXITCODE -ne 0 -or $copies -notmatch '^\d+$') { throw $T.LinuxFailed }
        Write-Host ($T.CleanCopies -f ([int64]$copies / 1024))
    }
    if (-not $folders -and [int64]$copies -eq 0) { return }
    if (-not (Confirm-Step $T.CleanAll)) { throw $T.Cancelled }
    foreach ($item in $folders) { Remove-Item -LiteralPath $item.FullName -Recurse -Force }
    if ($KeepDays -le 0) { Invoke-Linux @('bash', $script, 'clean') }
    Write-Host $T.Cleaned
}
