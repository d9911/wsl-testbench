# Turns a file, a folder or a profile into the job file for Linux. Loaded by testbench.ps1.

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
    $known = 'name', 'app', 'command', 'entry', 'args', 'report', 'usb', 'access', 'modules', 'packages', 'logs', 'terminal'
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

# Linux packages in a folder, the newest first.
function Get-LinuxFiles([string]$Folder) {
    Get-ChildItem -LiteralPath $Folder -Recurse -Depth 3 -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '\.(AppImage|deb|rpm|tgz|tar\.\w+)$' -and $_.FullName -notmatch '[\\/](node_modules|\.git)[\\/]' } |
        Sort-Object LastWriteTime -Descending
}

# For -All: every package of a folder, or the file itself.
function Get-FilesOf([string]$Path) {
    $full = [IO.Path]::Combine((Get-Location).ProviderPath, $Path)
    if (-not (Test-Path -LiteralPath $full -PathType Container)) { return $Path }
    $files = @(Get-LinuxFiles $full)
    if (-not $files) { throw ($T.EmptyFolder -f $full) }
    $files | ForEach-Object { $_.FullName }
}

function Select-FileIn([string]$Folder) {
    $files = @(Get-LinuxFiles $Folder | Select-Object -First 20)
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

function ConvertTo-Shell([string]$Text) { "'" + $Text.Replace("'", "'\''") + "'" }

function Write-Job([hashtable]$Job, [string]$Path) {
    $lines = @('# Written by testbench.ps1. Read by app/linux/testbench.sh.')
    foreach ($key in 'name', 'app', 'command', 'entry', 'usb', 'proxy', 'offline', 'terminal') {
        $lines += "$key=" + (ConvertTo-Shell "$($Job[$key])")
    }
    foreach ($key in 'args', 'report', 'access', 'modules', 'packages', 'logs') {
        $lines += "$key=(" + ((@($Job[$key]) | Where-Object { $null -ne $_ } | ForEach-Object { ConvertTo-Shell "$_" }) -join ' ') + ')'
    }
    $lines += "smoke=$Smoke"
    [IO.File]::WriteAllText($Path, ($lines -join "`n") + "`n", (New-Object Text.UTF8Encoding $false))
}
