#Requires -Version 5.1
# Factorio 2.1.24+ provides --test-scenario and --test-save.
param(
    [Parameter(Mandatory)][string]$FactorioPath,
    [switch]$VanillaOnly
)
$ErrorActionPreference = 'Stop'
$exe = (Get-Item -LiteralPath $FactorioPath).FullName
$data = (Get-Item -LiteralPath (Join-Path (Split-Path $exe) '..\..\data')).FullName
$repo = Split-Path $PSScriptRoot
$zip = & (Join-Path $repo 'packAndDeployToFactorioPath.ps1') -PackageOnly
$info = Get-Content -Raw -LiteralPath (Join-Path $repo 'src\info.json') | ConvertFrom-Json
$temp = [IO.Path]::GetTempPath()
$root = Join-Path $temp ("WelcomeMOTD-" + [guid]::NewGuid().ToString('N'))
Write-Host "Isolated Factorio data and logs in $root"

function Invoke-FactorioTest([string]$Step, [string[]]$Arguments, [string]$Marker) {
    $log = Join-Path $work "$Step.log"
    $errors = Join-Path $work "$Step.err"
    $options = @('--config', """$work\config.ini""", '--mod-directory', """$mods""", '--disable-audio') + $Arguments
    $process = Start-Process -FilePath $exe -WindowStyle Hidden -WorkingDirectory $work -ArgumentList $options -RedirectStandardOutput $log -RedirectStandardError $errors -PassThru
    if (!$process.WaitForExit(120000)) {
        $process.Kill()
        throw "$mode $Step timed out. See $log"
    }
    $process.WaitForExit()
    if ($process.ExitCode -ne 0 -or !(Select-String -Quiet -SimpleMatch -LiteralPath $log -Pattern $Marker)) {
        Get-Content -LiteralPath $errors, $log | Select-Object -Last 25 | Out-Host
        throw "$mode $Step failed. See $log"
    }
    Write-Host "PASS $mode $Step"
}

$modes = @('vanilla')
if (!$VanillaOnly) { $modes += 'space-age' }
foreach ($mode in $modes) {
    $work = Join-Path $root $mode
    $mods = Join-Path $work 'mods'
    $scenario = Join-Path $work 'scenarios\motd'
    foreach ($directory in $mods, $scenario, "$work\saves") {
        [IO.Directory]::CreateDirectory($directory) | Out-Null
    }
    $utf8 = [Text.UTF8Encoding]::new($false)
    [IO.File]::WriteAllLines("$work\config.ini", @('[path]', "read-data=$data", "write-data=$work"), $utf8)
    $list = foreach ($name in 'base', 'recycler', 'quality', 'elevated-rails', 'space-age', $info.name) {
        @{name = $name; enabled = ($name -in 'base', $info.name -or $mode -eq 'space-age')}
    }
    $json = @{mods = $list} | ConvertTo-Json -Depth 4
    [IO.File]::WriteAllText("$mods\mod-list.json", $json, $utf8)
    Copy-Item -LiteralPath $zip.FullName -Destination $mods
    Copy-Item -LiteralPath "$PSScriptRoot\scenario.lua" -Destination "$scenario\control.lua"
    $save = """$work\saves\motd.zip"""
    Invoke-FactorioTest 'create' @('--create', $save, '--map-gen-seed', '4242') "Loading mod $($info.name) $($info.version)"
    Invoke-FactorioTest 'reload' @('--test-save', $save, '--test-ticks', '30') 'Ran 30 ticks'
    Invoke-FactorioTest 'consistency' @('--benchmark', $save, '--benchmark-runs', '2', '--benchmark-ticks', '120', '--benchmark-consistency') 'Performed 120 updates'
    $checksums = @(Select-String -LiteralPath "$work\consistency.log" -Pattern '^\s*checksum: (\d+)' | ForEach-Object { $_.Matches[0].Groups[1].Value })
    if ($checksums.Count -ne 2 -or $checksums[0] -ne $checksums[1]) { throw "$mode checksums did not match" }
    $options = @('--test-scenario', 'motd', '--test-arg', $mode, '--test-ticks', '60')
    Invoke-FactorioTest 'scenario' $options 'MOTD scenario passed'

    # Keep test-only code out of the verified ZIP and the installed mod directory.
    $mods = Join-Path $work 'instrumented'
    [IO.Compression.ZipFile]::ExtractToDirectory($zip.FullName, $mods)
    [IO.File]::WriteAllText("$mods\mod-list.json", $json, $utf8)
    $control = Join-Path $mods "$($zip.BaseName)\control.lua"
    [IO.File]::AppendAllText($control, [Environment]::NewLine + [IO.File]::ReadAllText("$PSScriptRoot\handlers.lua"), $utf8)
    Copy-Item -LiteralPath "$PSScriptRoot\foreign.lua" -Destination "$scenario\control.lua" -Force
    Invoke-FactorioTest 'handlers' $options 'MOTD handlers passed'
}
