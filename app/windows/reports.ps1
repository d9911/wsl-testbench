# Tables and files about runs. Loaded by testbench.ps1.

function Format-Html([object]$Text) { [Net.WebUtility]::HtmlEncode("$Text") }

# "Rows" have Label, Result, Reason, Folder and Data, the content of result.json.
function Write-HtmlReport([object[]]$Rows, [string]$Path) {
    $up = if ((Split-Path -Leaf (Split-Path -Parent $Path)) -eq 'runs') { '' } else { '../' }
    $body = foreach ($row in $Rows) {
        $data = $row.Data
        $label = Format-Html $row.Label
        $picture = ''
        if ($row.Folder) {
            $link = $up + [Uri]::EscapeDataString($row.Folder)
            $label = '<a href="{0}/">{1}</a>' -f $link, $label
            if (Test-Path -LiteralPath ([IO.Path]::Combine($root, 'build', 'runs', $row.Folder, 'window-first.png'))) {
                $picture = '<a href="{0}/window-first.png"><img src="{0}/window-first.png" alt=""></a>' -f $link
            }
        }
        $label += '<br><small>{0}</small>' -f (Format-Html (Get-Field $data 'distribution'))
        $notes = Format-Html $row.Reason
        $hints = @(Get-Field $data 'hints' | Where-Object { $_ } | ForEach-Object { '<li>{0}</li>' -f (Format-Html $_) })
        if ($hints) { $notes += '<ul>{0}</ul>' -f ($hints -join '') }
        $cells = @(('<b class="{0}">{0}</b>' -f $row.Result), $label, $notes)
        $cells += foreach ($name in 'seconds', 'memoryMb', 'cpuSeconds') { Format-Html (Get-Field $data $name) }
        $cells += $picture
        '<tr>{0}</tr>' -f (@($cells | ForEach-Object { '<td>{0}</td>' -f $_ }) -join '')
    }
    $passed = @($Rows | Where-Object { $_.Result -eq 'PASS' }).Count
    $page = @"
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>WSL Testbench: $passed of $(@($Rows).Count) passed</title>
<style>
:root { color-scheme: light dark }
body { font: 16px/1.5 system-ui, sans-serif; max-width: 1100px; margin: 2rem auto; padding: 0 1rem }
table { border-collapse: collapse; width: 100% }
th, td { text-align: left; vertical-align: top; padding: .5rem; border-bottom: 1px solid #8886 }
img { width: 220px; border: 1px solid #8886 }
ul { margin: .3rem 0; padding-left: 1.2rem }
.PASS { color: #17a673 } .FAIL { color: #e5484d }
</style></head><body>
<h1>$passed of $(@($Rows).Count) passed</h1>
<p>WSL Testbench $(Get-OwnVersion), $(Get-Date -Format 'yyyy-MM-dd HH:mm')</p>
<table><tr><th>Result</th><th>Application</th><th>Notes</th><th>Seconds</th><th>Memory, MB</th><th>Processor, s</th><th>Window</th></tr>
$($body -join "`n")
</table></body></html>
"@
    [IO.File]::WriteAllText($Path, $page, (New-Object Text.UTF8Encoding $false))
}

# The format that CI systems show as a list of tests.
function Write-JUnit([object[]]$Rows, [string]$Path) {
    $settings = New-Object Xml.XmlWriterSettings
    $settings.Indent = $true
    $settings.Encoding = New-Object Text.UTF8Encoding $false
    $xml = [Xml.XmlWriter]::Create($Path, $settings)
    try {
        $xml.WriteStartElement('testsuite')
        $xml.WriteAttributeString('name', 'WSL Testbench')
        $xml.WriteAttributeString('tests', "$(@($Rows).Count)")
        $xml.WriteAttributeString('failures', "$(@($Rows | Where-Object { $_.Result -ne 'PASS' }).Count)")
        foreach ($row in $Rows) {
            $xml.WriteStartElement('testcase')
            $xml.WriteAttributeString('name', $row.Label)
            $xml.WriteAttributeString('time', "$([int](Get-Field $row.Data 'seconds'))")
            if ($row.Result -ne 'PASS') {
                $xml.WriteStartElement('failure')
                $xml.WriteAttributeString('message', "$($row.Reason)")
                $xml.WriteString((@(Get-Field $row.Data 'hints') -join "`n"))
                $xml.WriteEndElement()
            }
            $xml.WriteEndElement()
        }
        $xml.WriteEndElement()
    } finally { $xml.Close() }
}

# All runs, or those with the text in the name, as a table and as a page.
function Show-Runs([string]$Filter) {
    $rows = @(foreach ($item in Get-RunFolders) {
        $data = Read-Result $item.FullName
        if (-not $data -or $item.Name -notlike "*$Filter*") { continue }
        [pscustomobject]@{ Label = $item.Name; Result = $data.result; Reason = $data.reason; Folder = $item.Name; Data = $data }
    })
    if (-not $rows) { Write-Host $T.NoRuns; return }
    foreach ($row in $rows) {
        Write-Host ('{0}  {1}  {2,4} s  {3,5} MB  {4}' -f $row.Result, $row.Label, $row.Data.seconds, (Get-Field $row.Data 'memoryMb'), $row.Reason).TrimEnd() `
            -ForegroundColor $(if ($row.Result -eq 'PASS') { 'Green' } else { 'Red' })
    }
    [array]::Reverse($rows)
    Write-HtmlReport $rows ([IO.Path]::Combine($root, 'build', 'runs', 'index.html'))
    Write-Host ($T.Saved -f 'build\runs\index.html')
}

# One ZIP for a bug report. The names of the user and the computer are replaced in the texts.
function Save-Report([string]$Filter) {
    $folder = Get-RunFolders | Where-Object { $_.Name -like "*$Filter*" -and (Test-Path -LiteralPath (Join-Path $_.FullName 'result.json')) } | Select-Object -Last 1
    if (-not $folder) { throw $T.NoRuns }
    $files = @(Get-ChildItem -LiteralPath $folder.FullName -Recurse -File)
    foreach ($file in $files) { Write-Host ('{0,9:N0}  {1}' -f $file.Length, $file.FullName.Substring($folder.FullName.Length + 1)) }
    Write-Host $T.ReportWarning -ForegroundColor Yellow
    if (-not (Confirm-Step $T.ReportSave)) { throw $T.Cancelled }
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $target = [IO.Path]::Combine($root, 'build', "report-$($folder.Name).zip")
    if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target }
    $names = @(@($env:USERNAME, 'user'), @($env:COMPUTERNAME, 'computer') | Where-Object { $_[0] })
    $zip = [IO.Compression.ZipFile]::Open($target, 'Create')
    try {
        foreach ($file in $files) {
            $name = $file.FullName.Substring($folder.FullName.Length + 1).Replace('\', '/')
            if ($file.Extension -notin '.txt', '.log', '.json', '.csv', '.sh') {
                $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $name)
                continue
            }
            $text = [IO.File]::ReadAllText($file.FullName)
            foreach ($pair in $names) { $text = [regex]::Replace($text, '(?<!\w)' + [regex]::Escape($pair[0]) + '(?!\w)', $pair[1], 'IgnoreCase') }
            $writer = New-Object IO.StreamWriter ($zip.CreateEntry($name).Open())
            try { $writer.Write($text) } finally { $writer.Dispose() }
        }
    } finally { $zip.Dispose() }
    Write-Host ($T.Saved -f "build\report-$($folder.Name).zip")
}
