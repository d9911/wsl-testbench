# Folders of the runs: several files in a row, and cleaning. Loaded by testbench.ps1.

function Get-RunFolders {
    $path = [IO.Path]::Combine($root, 'build', 'runs')
    if (Test-Path -LiteralPath $path) {
        Get-ChildItem -LiteralPath $path -Directory | Where-Object { $_.Name -match '^\d{8}-\d{6}-' } | Sort-Object Name
    }
}

# Tests the files one after another and ends with a table. Sets the exit code.
# The output is not captured: an application may need the real console.
function Start-Several([string[]]$Files, [hashtable]$Options) {
    $rows = @()
    foreach ($file in $Files) {
        Write-Host ''
        Write-Host "[$($rows.Count + 1)/$($Files.Count)] $file" -ForegroundColor Cyan
        $before = @(Get-RunFolders | ForEach-Object { $_.Name })
        & (Join-Path $PSScriptRoot 'testbench.ps1') -App $file @Options
        $row = [pscustomobject]@{ Result = 'FAIL'; File = [IO.Path]::GetFileName($file); Reason = $T.NotStarted }
        $new = Get-RunFolders | Where-Object { $_.Name -notin $before } | Select-Object -Last 1
        $report = if ($new) { Join-Path $new.FullName 'result.json' }
        if ($report -and (Test-Path -LiteralPath $report)) {
            $data = [IO.File]::ReadAllText($report) | ConvertFrom-Json
            $row.Result = $data.result
            $row.Reason = if ($data.reason) { $data.reason } elseif ($data.result -eq 'FAIL') { "exit $($data.exit)" } else { '' }
        }
        $rows += $row
    }
    Write-Host ''
    foreach ($row in $rows) {
        Write-Host ('{0}  {1}  {2}' -f $row.Result, $row.File, $row.Reason).TrimEnd() -ForegroundColor $(if ($row.Result -eq 'PASS') { 'Green' } else { 'Red' })
    }
    $script:code = [int](@($rows | Where-Object { $_.Result -ne 'PASS' }).Count -gt 0)
}

# Deletes the results of earlier runs and the copies of packages in Linux, after a question.
function Clear-Runs {
    $folders = @(Get-RunFolders)
    $size = 0
    foreach ($item in $folders) { foreach ($file in Get-ChildItem -LiteralPath $item.FullName -Recurse -File -Force) { $size += $file.Length } }
    $copies = "$(Invoke-Linux @('bash', 'app/linux/testbench.sh', 'space'))".Trim()
    if ($LASTEXITCODE -ne 0 -or $copies -notmatch '^\d+$') { throw $T.LinuxFailed }
    Write-Host ($T.CleanRuns -f $folders.Count, ($size / 1MB))
    Write-Host ($T.CleanCopies -f ([int64]$copies / 1024))
    if (-not $folders -and [int64]$copies -eq 0) { return }
    if (-not (Confirm-Step $T.CleanAll)) { throw $T.Cancelled }
    foreach ($item in $folders) { Remove-Item -LiteralPath $item.FullName -Recurse -Force }
    Invoke-Linux @('bash', 'app/linux/testbench.sh', 'clean')
    Write-Host $T.Cleaned
}
