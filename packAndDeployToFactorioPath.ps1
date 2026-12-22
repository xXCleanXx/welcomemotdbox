#Requires -Version 5.1
<#
.SYNOPSIS
    Build and verify a Factorio Mod Portal ZIP, then install it locally.
.PARAMETER PackageOnly
    Leave the verified ZIP in dist without installing it.
.PARAMETER ModPath
    Override the Factorio mods directory, for example for a portable installation.
#>
[CmdletBinding()]
param(
    [switch]$PackageOnly,
    [string]$ModPath = (Join-Path $env:APPDATA 'Factorio\mods')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$source = Join-Path $PSScriptRoot 'src'
$info = Get-Content -LiteralPath (Join-Path $source 'info.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if ($info.name -cnotmatch '^[A-Za-z0-9_-]{4,49}$' -or $info.version -notmatch '^\d{1,5}\.\d{1,5}\.\d{1,5}$' -or
    ($info.version.Split('.') | Where-Object { [int]$_ -gt 65535 })) {
    throw 'Invalid Factorio mod name or version in src\info.json.'
}

$package = "$($info.name)_$($info.version)"
$dist = Join-Path $PSScriptRoot 'dist'
$zipPath = Join-Path $dist "$package.zip"
$files = @{}
foreach ($file in Get-ChildItem -LiteralPath $source -File -Recurse) {
    $relative = $file.FullName.Substring($source.Length + 1).Replace('\', '/')
    if ($relative -match '(^|/)\.' -or $file.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
    if ($relative -match '^(info\.json|changelog\.txt|thumbnail\.png|[^/]+\.lua|(prototypes|scripts)/.+\.lua|graphics/.+\.png|locale/[^/]+/[^/]+\.cfg|migrations/.+\.(lua|json))$') {
        $files["$package/$relative"] = $file.FullName
    }
}
foreach ($required in 'info.json','control.lua','data.lua','settings.lua','thumbnail.png','changelog.txt','locale/en/strings.cfg','locale/de/strings.cfg') {
    if (!$files.ContainsKey("$package/$required")) { throw "Missing $required" }
}

function Confirm-ModArchive([string]$Path) {
    $archive = [IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $remaining = $files.Clone()
        foreach ($entry in $archive.Entries) {
            $original = $remaining[$entry.FullName]
            if (!$original) { throw "Unexpected or duplicate entry $($entry.FullName)" }
            $stream = $entry.Open()
            try { $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
            finally { $stream.Dispose() }
            if ($hash -ne (Get-FileHash -LiteralPath $original -Algorithm SHA256).Hash) {
                throw "Content mismatch in $($entry.FullName)"
            }
            $remaining.Remove($entry.FullName)
        }
        if ($remaining.Count) { throw "Incomplete ZIP, missing $($remaining.Keys -join ', ')" }
    }
    finally { $archive.Dispose() }
}

# Stage on the destination volume so replacement never exposes a partially written ZIP.
function Install-ModArchive([string]$Directory, [string]$InputZip) {
    [IO.Directory]::CreateDirectory($Directory) | Out-Null
    $target = Join-Path $Directory "$package.zip"
    $temporary = Join-Path $Directory ([IO.Path]::GetRandomFileName())
    try {
        if ($InputZip) {
            [IO.File]::Copy($InputZip, $temporary)
        }
        else {
            $archive = [IO.Compression.ZipFile]::Open($temporary, 'Create')
            try {
                foreach ($name in $files.Keys | Sort-Object) {
                    [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $files[$name], $name) | Out-Null
                }
            }
            finally { $archive.Dispose() }
        }
        Confirm-ModArchive $temporary
        if ([IO.File]::Exists($target)) {
            [IO.File]::Replace($temporary, $target, [System.Management.Automation.Language.NullString]::Value)
        }
        else {
            [IO.File]::Move($temporary, $target)
        }
    }
    finally {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

Install-ModArchive $dist
if (!$PackageOnly) {
    $ModPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ModPath)
    foreach ($folder in $package, $info.name) {
        $unpacked = Join-Path $ModPath $folder
        if (Test-Path -LiteralPath $unpacked -PathType Container) {
            throw "An unpacked copy would shadow the ZIP. Preserved $unpacked"
        }
    }
    Install-ModArchive $ModPath $zipPath
    Write-Host "Installed and verified $(Join-Path $ModPath "$package.zip")"
}
Get-Item -LiteralPath $zipPath
