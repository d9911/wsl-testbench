# Turns a file, a folder or a profile into the job file for Linux. Loaded by testbench.ps1.

# Profiles: app\profiles\*.json are examples, app\profiles\local\*.json are yours and stay out of Git.
function Get-Profiles {
    $seen = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($folder in 'app\profiles\local', 'app\profiles') {
        $path = Join-Path $root $folder.Replace('\', [IO.Path]::DirectorySeparatorChar)
        if (-not (Test-Path -LiteralPath $path)) { continue }
        foreach ($file in Get-ChildItem -LiteralPath $path -Filter '*.json' -File | Where-Object { $_.Name -ne 'testbench.schema.json' } | Sort-Object Name) {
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

# The schema is the one list of allowed keys, for this script and for editors.
function Get-ProfileKeys {
    $schema = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'app', 'profiles', 'testbench.schema.json')) | ConvertFrom-Json
    $schema.properties.PSObject.Properties | ForEach-Object { $_.Name }
}

function Add-Keys([hashtable]$Job, [object]$Data, [string]$Source) {
    $known = @(Get-ProfileKeys)
    foreach ($property in $Data.PSObject.Properties) {
        if ($property.Name -notin $known) { throw ($T.UnknownKey -f $property.Name, $Source, (($known | Where-Object { $_ -ne '$schema' }) -join ', ')) }
        $Job[$property.Name] = $property.Value
    }
}

function Read-ProfileFile([IO.FileInfo]$File) {
    $result = @{}
    Add-Keys $result ([IO.File]::ReadAllText($file.FullName) | ConvertFrom-Json) $file.Name
    if ($Only) {
        # One of "checks" adds to the common settings and replaces them.
        $one = @($result['checks'] | Where-Object { $_ -and $_.name -eq $Only }) | Select-Object -First 1
        if (-not $one) { throw ($T.NoCheck -f $Only, $file.Name) }
        Add-Keys $result $one $file.Name
    }
    $result.Remove('checks')
    if (-not $result.ContainsKey('name')) {
        $result['name'] = if ($file.Name -eq 'testbench.json') { $file.Directory.Name } else { $file.BaseName }
    }
    foreach ($key in 'app', 'previous') { if ($result[$key]) { $result[$key] = Find-ProfileFile $file $result[$key] } }
    $result
}

# Relative to the profile. A pattern such as build/*.AppImage means the newest match.
function Find-ProfileFile([IO.FileInfo]$File, [string]$Text) {
    $path = [IO.Path]::Combine($file.DirectoryName, $Text.Replace('\', [IO.Path]::DirectorySeparatorChar))
    if (Test-Path -LiteralPath $path) { return $path }
    $match = Get-ChildItem -Path $path -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
    if (-not $match) { throw ($T.NoFile -f $path) }
    $match
}

# A project brings its own testbench.json. It may come from someone else, so show it first.
function Read-Project([IO.FileInfo]$File) {
    $job = Read-ProfileFile $File
    if ($global:TestbenchTrusted -eq $File.FullName) { return $job }
    Write-Host ($T.ProjectFile -f $File.FullName) -ForegroundColor Cyan
    foreach ($key in 'app', 'command', 'args', 'env', 'packages', 'modules', 'access') {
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
    $answer = "$(Read-Host $T.ChooseFile)".Trim()
    if (-not $answer) { $answer = '1' }
    if ($answer -notmatch '^\d+$' -or [int]$answer -lt 1 -or [int]$answer -gt $files.Count) { throw $T.NothingChosen }
    $files[[int]$answer - 1].FullName
}

# Turns what the user typed or dropped into a job.
function Resolve-App([string]$Text) {
    if ($Text -match '^https?://') { return @{ app = (Get-Download $Text) } }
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
    $choices = @(@(Get-Profiles | ForEach-Object { $_.BaseName }) + @(Get-Recent) | Where-Object { $_ })
    Write-Host $T.Title -ForegroundColor Cyan
    for ($i = 0; $i -lt $choices.Count; $i++) { Write-Host ('{0,3}  {1}' -f ($i + 1), $choices[$i]) }
    $answer = "$(Read-Host $T.ChooseApp)".Trim().Trim('"')
    if (-not $answer) { throw $T.NothingChosen }
    if ($answer -match '^\d+$' -and [int]$answer -ge 1 -and [int]$answer -le $choices.Count) { $answer = $choices[[int]$answer - 1] }
    $script:apps = @($answer)
    $distros = @(Get-Distros)
    if (-not $Distro -and $distros.Count -gt 1) {
        for ($i = 0; $i -lt $distros.Count; $i++) { Write-Host ('{0,3}  {1}' -f ($i + 1), $distros[$i].Name) }
        $number = "$(Read-Host $T.ChooseDistro)".Trim()
        if ($number -match '^\d+$' -and [int]$number -ge 1 -and [int]$number -le $distros.Count) { $script:Distro = $distros[[int]$number - 1].Name }
    }
    Resolve-App $answer
}

# The last files, folders and profiles, the newest first.
function Get-Recent {
    $file = [IO.Path]::Combine($root, 'build', 'recent.txt')
    if (Test-Path -LiteralPath $file) { [IO.File]::ReadAllLines($file) | Where-Object { $_ } }
}

function Add-Recent([string[]]$Names) {
    if (-not $Names -or $Names[0] -match '^https?://') { return }
    $name = $Names[0]
    if ($name -in @(Get-Profiles | ForEach-Object { $_.BaseName })) { return }
    if (Test-Path -LiteralPath $name) { $name = (Resolve-Path -LiteralPath $name).ProviderPath }
    $list = @($name) + @(Get-Recent | Where-Object { $_ -ne $name }) | Select-Object -First 5
    [IO.File]::WriteAllLines([IO.Path]::Combine($root, 'build', 'recent.txt'), [string[]]$list)
}

# Splits text like a shell: words and "parts in quotes".
function Split-Words([string]$Text) {
    foreach ($match in [regex]::Matches($Text, '(?:[^\s"'']|"[^"]*"|''[^'']*'')+')) { $match.Value -replace '["'']' }
}

# The options of the command line are stronger than the profile.
function Set-JobOptions([hashtable]$Job) {
    $names = @{ Command = 'command'; Entry = 'entry'; Smoke = 'smoke'; Timeout = 'timeout'; Expect = 'expect'; ExitCode = 'exitCode'
        WorkFolder = 'workFolder'; Language = 'language'; Display = 'display'; Sha256 = 'sha256'; Previous = 'previous'
        Terminal = 'terminal'; CleanHome = 'cleanHome'; Software = 'software'; NoNetwork = 'noNetwork'; NoDrives = 'noDrives'; Picture = 'picture' }
    foreach ($name in $names.Keys) { if ($given.ContainsKey($name)) { $Job[$names[$name]] = $given[$name] } }
    if ($Arguments) { $Job['args'] = @(Split-Words $Arguments) }
    if ($Variables) { $Job['env'] = @($Variables -split ';' | Where-Object { $_ }) }
    if ($Packages) { $Job['packages'] = @($Job['packages']) + ($Packages -split '[,\s]+' | Where-Object { $_ }) }
    if ($Job['env'] -is [Management.Automation.PSCustomObject]) {
        $Job['env'] = @($Job['env'].PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" })
    }
    if ($Previous) { $Job['previous'] = (Resolve-Path -LiteralPath $Previous).ProviderPath }
    if (-not $Job['app'] -and -not $Job['command']) { throw $T.NothingChosen }
    if ($Job['sha256']) {
        $sum = (Get-FileHash -LiteralPath $Job['app'] -Algorithm SHA256).Hash
        if ($sum -ne "$($Job['sha256'])".Trim()) { throw ($T.WrongSum -f $sum.ToLower()) }
    }
    if (-not $Job['name']) { $Job['name'] = if ($Job['app']) { [IO.Path]::GetFileName($Job['app']) -replace '(\.pkg)?(\.tar)?\.[A-Za-z0-9]+$' } else { 'command' } }
    # The name becomes a folder name in Windows and in Linux.
    $Job['name'] = ($Job['name'] -replace '[^A-Za-z0-9._-]', '-').Trim('.', '-')
    if (-not $Job['name']) { $Job['name'] = 'app' }
}

function ConvertTo-Shell([string]$Text) { "'" + $Text.Replace("'", "'\''") + "'" }

function Write-Job([hashtable]$Job, [string]$Path) {
    $lines = @('# Written by testbench.ps1. Read by app/linux/testbench.sh.')
    foreach ($key in 'name', 'app', 'command', 'entry', 'usb', 'proxy', 'offline', 'expect', 'exitCode', 'display', 'language', 'previous') {
        $lines += "$($key.ToLower())=" + (ConvertTo-Shell "$($Job[$key])")
    }
    $lines += 'workdir=' + (ConvertTo-Shell "$($Job['workFolder'])")
    foreach ($key in 'terminal', 'cleanHome', 'software', 'noNetwork', 'noDrives', 'picture') {
        $lines += "$($key.ToLower())=$(if ($Job[$key]) { '1' })"
    }
    foreach ($key in 'args', 'report', 'access', 'modules', 'packages', 'logs', 'env') {
        $lines += "$key=(" + ((@($Job[$key]) | Where-Object { $null -ne $_ } | ForEach-Object { ConvertTo-Shell "$_" }) -join ' ') + ')'
    }
    foreach ($key in 'smoke', 'timeout') { $lines += "$key=$([int]$Job[$key])" }
    [IO.File]::WriteAllText($Path, ($lines -join "`n") + "`n", (New-Object Text.UTF8Encoding $false))
}
