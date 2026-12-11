# Environment self-check for the w_lykan_hypersport vehicle mod project.
# Compatible with Windows PowerShell 5.1 and PowerShell 7.
# ASCII-only on purpose, so it parses under PowerShell 5.1 without a BOM.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\check-env.ps1
[CmdletBinding()]
param(
    [string]$GamePath = 'G:\SteamLibrary\steamapps\common\Cyberpunk 2077',
    [string]$RepoRoot = ''
)

$script:ok   = 0
$script:warn = 0
$script:bad  = 0

function Item([string]$state, [string]$name, [string]$detail) {
    switch ($state) {
        'OK'   { Write-Host '[ OK ] ' -ForegroundColor Green  -NoNewline; $script:ok++ }
        'WARN' { Write-Host '[WARN] ' -ForegroundColor Yellow -NoNewline; $script:warn++ }
        'FAIL' { Write-Host '[FAIL] ' -ForegroundColor Red    -NoNewline; $script:bad++ }
    }
    Write-Host ("{0,-28} {1}" -f $name, $detail)
}

if (-not $RepoRoot) { $RepoRoot = Split-Path -Parent $PSScriptRoot }
$RepoRoot = (Resolve-Path -LiteralPath $RepoRoot).Path

Write-Host '--- Game ---' -ForegroundColor Cyan
$exe = Join-Path $GamePath 'bin\x64\Cyberpunk2077.exe'
if (Test-Path -LiteralPath $exe) {
    $v = (Get-Item -LiteralPath $exe).VersionInfo
    Item OK 'game' "$GamePath  (exe $($v.FileVersion) / release $($v.ProductVersion))"
} else {
    Item FAIL 'game' "not found: $exe"
}

Write-Host '--- Framework plugins ---' -ForegroundColor Cyan
$plugins = [ordered]@{
    ArchiveXL = 'red4ext\plugins\ArchiveXL'
    TweakXL   = 'red4ext\plugins\TweakXL'
    Codeware  = 'red4ext\plugins\Codeware'
}
foreach ($k in $plugins.Keys) {
    $dir = Join-Path $GamePath $plugins[$k]
    $dll = Get-ChildItem -LiteralPath $dir -Filter '*.dll' -ErrorAction SilentlyContinue |
           Select-Object -First 1
    if ($dll) { Item OK $k $dll.VersionInfo.FileVersion }
    else      { Item FAIL $k 'not installed' }
}
if (Test-Path -LiteralPath (Join-Path $GamePath 'engine\tools\scc.exe')) {
    Item OK 'redscript' 'engine\tools\scc.exe present'
} else {
    Item WARN 'redscript' 'scc.exe not found (optional for pure vehicle mods)'
}

Write-Host '--- Toolchain ---' -ForegroundColor Cyan
$wkitCandidates = @('E:\WolvenKit\WolvenKit.exe', 'C:\Program Files\WolvenKit\WolvenKit.exe', 'C:\Program Files (x86)\WolvenKit\WolvenKit.exe')
$wkit = $wkitCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if ($wkit) { Item OK 'WolvenKit' $wkit }
else       { Item FAIL 'WolvenKit' 'not installed - see docs\02 environment guide' }

$blender = $null
$blenderDirs = @(Get-ChildItem -LiteralPath 'E:\' -Directory -Filter 'blender-*' -ErrorAction SilentlyContinue)
foreach ($d in $blenderDirs) {
    $candidate = Join-Path $d.FullName 'blender.exe'
    if (Test-Path -LiteralPath $candidate) { $blender = $candidate; break }
}
if ($blender) { Item OK 'Blender' $blender } else { Item FAIL 'Blender' 'blender.exe not found' }

if (Get-Command dotnet -ErrorAction SilentlyContinue) {
    $rt = @(dotnet --list-runtimes 2>$null | Where-Object { $_ -match 'WindowsDesktop' })
    if ($rt.Count -gt 0) { Item OK '.NET Desktop Runtime' $rt[0] }
    else                 { Item WARN '.NET Desktop Runtime' 'missing WindowsDesktop runtime (required by WolvenKit)' }
} else {
    Item WARN '.NET' 'dotnet not found'
}

Write-Host '--- Repository templates ---' -ForegroundColor Cyan
$files = @(
    'README.md',
    'docs\01-roadmap.md',
    'docs\02-environment.md',
    'docs\03-file-anatomy.md',
    'docs\04-troubleshooting.md',
    'docs\05-assets-licensing.md',
    'src\tweaks\w_lykan_hypersport.tweak',
    'src\w_lykan_hypersport.archive.xl',
    'src\localization\en-us.json',
    'src\localization\zh-cn.json',
    'tools\build.ps1'
)
foreach ($f in $files) {
    $p = Join-Path $RepoRoot $f
    if (Test-Path -LiteralPath $p) { Item OK $f '' } else { Item FAIL $f 'missing' }
}

Write-Host '--- JSON syntax ---' -ForegroundColor Cyan
foreach ($j in @('src\localization\en-us.json', 'src\localization\zh-cn.json')) {
    $p = Join-Path $RepoRoot $j
    if (Test-Path -LiteralPath $p) {
        try {
            $null = Get-Content -LiteralPath $p -Raw -Encoding UTF8 | ConvertFrom-Json
            Item OK $j 'valid JSON'
        } catch {
            Item FAIL $j "invalid JSON: $($_.Exception.Message)"
        }
    }
}

Write-Host ''
Write-Host ("Summary: OK=$($script:ok)  WARN=$($script:warn)  FAIL=$($script:bad)") -ForegroundColor Cyan
if ($script:bad -gt 0) { exit 1 }
