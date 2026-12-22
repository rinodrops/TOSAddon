param([string] $Id = 'tpjoyext_rd')

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root '_dist'
& node (Join-Path $PSScriptRoot 'build.cjs') $Id
if ($LASTEXITCODE -ne 0) { throw 'IPF build failed' }

$catalog = Get-Content -LiteralPath (Join-Path $root 'addons.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$addon = $catalog | Where-Object { $_.file -eq $Id }
$name = '_{0}-{1}-{2}.ipf' -f $addon.file, $addon.unicode, $addon.fileVersion
$source = Join-Path $dist "manual/$name"
$archive = Join-Path $dist ($addon.releaseTag + '-manual.zip')
$data = "data/$name"
$settings = "addons/$Id/"
$files = [ordered]@{ $data = $source }
if ($Id -in @('cloverfinder_rd', 'popupquestwarp_rd', 'mini_addons_rd')) {
    # Keep the license and corresponding source outside the game directories.
    foreach ($file in @('LICENSE', 'README.md', "src/$Id.lua", "src/$Id.xml")) {
        $files["source/addons/$Id/$file"] = Join-Path $root "addons/$Id/$file"
    }
    foreach ($file in @('tools/build.cjs', 'tools/ipf.cjs', 'tools/manual.ps1')) {
        $files["source/$file"] = Join-Path $root $file
    }
    # Only the packaged addon belongs in the standalone source catalog.
    $single = Join-Path $dist ($addon.releaseTag + '-addons.json')
    $json = ConvertTo-Json -InputObject @($addon) -Depth 16
    [IO.File]::WriteAllText($single, $json, [Text.UTF8Encoding]::new($false))
    $files['source/addons.json'] = $single
    if ($Id -eq 'mini_addons_rd') {
        foreach ($guide in @('README.en.md', 'README.ko.md')) {
            $files["source/addons/$Id/$guide"] = Join-Path $root "addons/$Id/$guide"
        }
        $files['source/NOTICE.md'] = Join-Path $root 'NOTICE.md'
    }
}

# Preserve the Unicode filename and create an empty directory for first-run settings.
Add-Type -AssemblyName System.IO.Compression
$stream = [IO.File]::Open($archive, [IO.FileMode]::Create, [IO.FileAccess]::Write)
try {
    $zip = [IO.Compression.ZipArchive]::new($stream, 'Create', $true, [Text.Encoding]::UTF8)
    try {
        $stamp = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
        $folder = $zip.CreateEntry($settings)
        $folder.LastWriteTime = $stamp
        foreach ($key in $files.Keys) {
            $entry = $zip.CreateEntry($key, [IO.Compression.CompressionLevel]::NoCompression)
            $entry.LastWriteTime = $stamp
            $out = $entry.Open()
            try {
                $bytes = [IO.File]::ReadAllBytes($files[$key])
                $out.Write($bytes, 0, $bytes.Length)
            } finally { $out.Dispose() }
        }
    } finally { $zip.Dispose() }
} finally { $stream.Dispose() }

$stream = [IO.File]::OpenRead($archive)
try {
    $zip = [IO.Compression.ZipArchive]::new($stream, 'Read')
    try {
        if ($zip.Entries.Count -ne ($files.Count + 1) -or !$zip.GetEntry($settings)) { throw 'Invalid ZIP layout' }
        foreach ($key in $files.Keys) {
            $inputStream = $zip.GetEntry($key).Open()
            try {
                $hash = (Get-FileHash -InputStream $inputStream).Hash
                if ($hash -ne (Get-FileHash -LiteralPath $files[$key]).Hash) { throw "Hash mismatch for $key" }
            } finally { $inputStream.Dispose() }
        }
    } finally { $zip.Dispose() }
} finally { $stream.Dispose() }
Write-Output "Verified $archive"
