# Sonl source submission package (D7)
# Usage: powershell -ExecutionPolicy Bypass -File tool\package.ps1
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$stage = Join-Path $env:TEMP ('sonl-package-' + [guid]::NewGuid().ToString('N'))
$zip = Join-Path $root 'Sonl_src.zip'

# Generated, secret, local-data and upload directories must never enter the archive.
$excludedDirs = @(
    'build', '.dart_tool', '.gradle', '.kotlin', '.git', 'memory', 'out',
    '.package-staging', '.idea', '.vscode', 'coverage', '.pub-cache',
    'uploads', 'backup', 'Pods', '.symlinks'
)

$excludedFileNames = @(
    'key.properties', 'local.properties', 'AGENTS.md',
    '.flutter-plugins', '.flutter-plugins-dependencies', '.packages',
    'Thumbs.db', '.DS_Store', 'desktop.ini'
)

function Test-ExcludedDir([string]$name) {
    return $excludedDirs -contains $name
}

function Test-ExcludedFile([string]$name) {
    if ($excludedFileNames -contains $name) { return $true }
    foreach ($ext in @('.jks', '.keystore', '.pem', '.apk', '.aab', '.zip', '.log')) {
        if ($name.EndsWith($ext, [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    if ($name -like '*.tar.gz') { return $true }
    if ($name -like '*.db' -or $name -like '*.db-*') { return $true }
    if ($name -like '.env' -or $name -like '.env.*') { return $true }
    return $false
}

function Copy-PackageItem([string]$source, [string]$destination, [string]$name) {
    if (Test-Path -LiteralPath $source -PathType Leaf) {
        if (-not (Test-ExcludedFile $name)) {
            Copy-Item -LiteralPath $source -Destination $destination -Force
        }
        return
    }
    if (Test-ExcludedDir $name) { return }
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    foreach ($child in Get-ChildItem -LiteralPath $source -Force) {
        $target = Join-Path $destination $child.Name
        if ($child.PSIsContainer) {
            if (-not (Test-ExcludedDir $child.Name)) {
                Copy-PackageItem -source $child.FullName -destination $target -name $child.Name
            }
        } elseif (-not (Test-ExcludedFile $child.Name)) {
            Copy-Item -LiteralPath $child.FullName -Destination $target -Force
        }
    }
}

Write-Host '[1/5] flutter clean ...'
$flutter = (Get-Command flutter -ErrorAction SilentlyContinue).Source
if (-not $flutter) { $flutter = 'D:\Flutter\bin\flutter.bat' }
Push-Location (Join-Path $root 'app')
& $flutter clean
if ($LASTEXITCODE -ne 0) { Pop-Location; throw 'flutter clean failed' }
Pop-Location

Write-Host '[2/5] prepare staging ...'
if (Test-Path -LiteralPath $stage) {
    Remove-Item -LiteralPath $stage -Recurse -Force
}
New-Item -ItemType Directory -Path $stage -Force | Out-Null

$include = @('app', 'server', 'docs', 'README.md', 'LICENSE', '.gitignore')
foreach ($item in $include) {
    $source = Join-Path $root $item
    if (Test-Path -LiteralPath $source) {
        $target = Join-Path $stage $item
        if ((Get-Item -LiteralPath $source).PSIsContainer) {
            Copy-PackageItem -source $source -destination $target -name $item
        } elseif (-not (Test-ExcludedFile $item)) {
            Copy-Item -LiteralPath $source -Destination $target -Force
        }
    } else {
        Write-Warning "missing: $item"
    }
}

Write-Host '[3/5] compress ...'
if (Test-Path -LiteralPath $zip) {
    Remove-Item -LiteralPath $zip -Force
}
$entries = Get-ChildItem -LiteralPath $stage -Force | ForEach-Object { $_.FullName }
Compress-Archive -Path $entries -DestinationPath $zip -CompressionLevel Optimal

Write-Host '[4/5] verify archive contents ...'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
try {
    $forbidden = @()
    foreach ($entry in $archive.Entries) {
        $full = $entry.FullName -replace '\\', '/'
        $segments = $full.Split('/')
        $leaf = $segments[$segments.Length - 1]
        $inBadDir = $false
        foreach ($seg in $segments[0..($segments.Length - 2)]) {
            if (Test-ExcludedDir $seg) { $inBadDir = $true; break }
        }
        if ($inBadDir -or (Test-ExcludedFile $leaf)) {
            $forbidden += $full
        }
    }
    if ($forbidden.Count -gt 0) {
        throw ("Forbidden files in archive:`n" + ($forbidden -join "`n"))
    }
    $fileCount = ($archive.Entries | Where-Object { $_.Length -gt 0 }).Count
    Write-Host ("Archive OK: {0} files, {1:N0} bytes" -f $fileCount, (Get-Item -LiteralPath $zip).Length)
} finally {
    $archive.Dispose()
}

Write-Host '[5/5] cleanup ...'
if (Test-Path -LiteralPath $stage) {
    for ($i = 0; $i -lt 5; $i++) {
        try {
            Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction Stop
            break
        } catch {
            if ($i -eq 4) { Write-Warning "staging cleanup skipped: $stage" }
            Start-Sleep -Milliseconds 300
        }
    }
}

Write-Host "Done: $zip"
Write-Host 'Next: extract to a temp folder and verify dart pub get / flutter pub get / flutter analyze.'
