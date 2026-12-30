# Packs the files that a user needs into build\wsl-testbench.zip.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$root = Split-Path -Parent $PSScriptRoot
$version = [IO.File]::ReadAllText([IO.Path]::Combine($root, 'app', 'VERSION')).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw "Unexpected version in app/VERSION: $version" }

$files = @('README.md', 'LICENSE', 'command/Start.cmd', 'command/ReturnUsb.cmd', 'command/Clean.cmd')
foreach ($folder in 'app', 'docs') {
    $files += Get-ChildItem -LiteralPath (Join-Path $root $folder) -Recurse -File |
        ForEach-Object { $_.FullName.Substring($root.Length + 1).Replace('\', '/') } |
        # Your own profiles stay on your computer. Notes for developers stay on GitHub.
        Where-Object { $_ -notlike 'app/profiles/local/*' -and $_ -notlike '*/desktop.ini' -and $_ -notin 'docs/CONTRIBUTING.md', 'docs/ROADMAP.md' }
}
foreach ($file in $files | Where-Object { $_ -like '*.sh' }) {
    if ([IO.File]::ReadAllText((Join-Path $root $file)).Contains("`r")) { throw "Bash cannot read Windows line endings: $file" }
}

$null = New-Item -ItemType Directory -Path (Join-Path $root 'build') -Force
$target = [IO.Path]::Combine($root, 'build', 'wsl-testbench.zip')
if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target }
$archive = [IO.Compression.ZipFile]::Open($target, 'Create')
try {
    foreach ($file in $files | Sort-Object) {
        $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, (Join-Path $root $file), "wsl-testbench/$file")
    }
} finally { $archive.Dispose() }
# A manifest for Scoop: scoop install https://github.com/d9911/wsl-testbench/releases/latest/download/wsl-testbench.json
$manifest = [ordered]@{
    version = $version
    description = 'Runs Linux applications on Windows and gives them USB devices'
    homepage = 'https://github.com/d9911/wsl-testbench'
    license = 'MIT'
    url = "https://github.com/d9911/wsl-testbench/releases/download/v$version/wsl-testbench.zip"
    hash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLower()
    extract_dir = 'wsl-testbench'
    bin = , @('command\Start.cmd', 'testbench')
    persist = 'build', 'app\profiles\local'
}
[IO.File]::WriteAllText([IO.Path]::Combine($root, 'build', 'wsl-testbench.json'), ($manifest | ConvertTo-Json -Depth 3), (New-Object Text.UTF8Encoding $false))
Write-Host "build\wsl-testbench.zip: version $version, $($files.Count) files"
