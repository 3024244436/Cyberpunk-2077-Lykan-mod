# Build / deploy helper for the w_lykan_hypersport vehicle mod.
# Compatible with Windows PowerShell 5.1 and PowerShell 7.
# NOTE: this file is intentionally ASCII-only so it parses correctly in
#       PowerShell 5.1 regardless of file encoding (no BOM required).
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Deploy
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Package
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Deploy -Package
#
# Deploy : copy packed .archive / .archive.xl into <game>\archive\pc\mod,
#          copy src\tweaks\* into <game>\r6\tweaks\w_lykan_hypersport.
# Package: build dist\w_lykan_hypersport.zip (installable with Vortex).
[CmdletBinding()]
param(
    [string]$GamePath   = 'G:\SteamLibrary\steamapps\common\Cyberpunk 2077',
    [string]$ProjectDir = '',
    [string]$OutDir     = '',
    [switch]$Deploy,
    [switch]$Package
)

$ErrorActionPreference = 'Stop'

function Write-Step([string]$msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok([string]$msg)   { Write-Host "    $msg" -ForegroundColor Green }
function Write-Note([string]$msg) { Write-Host "    $msg" -ForegroundColor Yellow }
function Fail([string]$msg) {
    Write-Host "ERROR: $msg" -ForegroundColor Red
    exit 1
}

$repoRoot = Split-Path -Parent $PSScriptRoot
if (-not $ProjectDir) { $ProjectDir = Join-Path $repoRoot 'mod\w_lykan_hypersport' }
if (-not $OutDir)     { $OutDir     = Join-Path $repoRoot 'dist' }

$modName = 'w_lykan_hypersport'

if (-not $Deploy -and -not $Package) {
    Fail 'Nothing to do: pass -Deploy and/or -Package.'
}

# ------------------------------------------------------------- locate output
$resolved = Resolve-Path -LiteralPath $ProjectDir -ErrorAction SilentlyContinue
if (-not $resolved) {
    Fail "WolvenKit project not found: $ProjectDir (create it with File > New Project first)."
}
$ProjectDir = $resolved.Path

# (removed non-ascii comment)
# (removed non-ascii comment)
# (removed non-ascii comment)
$inputDirs = '\\source\\(resources|raw)\\'
$allArchives = @(Get-ChildItem -LiteralPath $ProjectDir -Filter '*.archive' -File -Recurse -ErrorAction SilentlyContinue |
                 Where-Object { $_.FullName -notmatch $inputDirs } |
                 Sort-Object LastWriteTime -Descending)
if ($allArchives.Count -eq 0) {
    Fail "No .archive found under $ProjectDir - run Pack in WolvenKit first."
}

# keep only the newest file per name
$seen = @{}
$archives = @()
foreach ($a in $allArchives) {
    if (-not $seen.ContainsKey($a.Name)) { $seen[$a.Name] = $true; $archives += $a }
}
Write-Ok ("found " + $archives.Count + " archive(s): " + (($archives | ForEach-Object { $_.Name }) -join ', '))

$xl = Get-ChildItem -LiteralPath $ProjectDir -Filter '*.archive.xl' -File -Recurse -ErrorAction SilentlyContinue |
      Where-Object { $_.FullName -notmatch '\\source\\raw\\' } |
      Select-Object -First 1
if (-not $xl) {
    $xlPath = Join-Path $repoRoot "src\$modName.archive.xl"
    if (Test-Path -LiteralPath $xlPath) {
        $xl = Get-Item -LiteralPath $xlPath
        Write-Note "No .archive.xl in project, using template: $xlPath"
    }
}

$tweakSrc = Join-Path $repoRoot 'src\tweaks'
if (-not (Test-Path -LiteralPath $tweakSrc)) { Fail "Missing tweak source folder: $tweakSrc" }

# ------------------------------------------------------------------- deploy
if ($Deploy) {
    Write-Step "Deploying to: $GamePath"
    $modDir = Join-Path $GamePath 'archive\pc\mod'
    if (-not (Test-Path -LiteralPath $modDir)) {
        Fail "Not a Cyberpunk 2077 root folder (missing archive\pc\mod): $GamePath"
    }

    try {
        foreach ($a in $archives) {
            Copy-Item -LiteralPath $a.FullName -Destination (Join-Path $modDir $a.Name) -Force
            Write-Ok "archive : $($a.Name)"
        }
        if ($xl) {
            Copy-Item -LiteralPath $xl.FullName -Destination (Join-Path $modDir "$modName.archive.xl") -Force
            Write-Ok "xl      : $modName.archive.xl"
        }

        $tweakDest = Join-Path $GamePath "r6\tweaks\$modName"
        New-Item -ItemType Directory -Path $tweakDest -Force | Out-Null
        Copy-Item -Path (Join-Path $tweakSrc '*') -Destination $tweakDest -Force
        Write-Ok "tweaks  : r6\tweaks\$modName\"
    }
    catch {
        Fail "Write failed: $($_.Exception.Message). Possible causes: sandbox denies writes outside the workspace, game is running, or the folder needs elevated rights."
    }

    Write-Host ''
    Write-Note 'Localization JSON must be packed INSIDE the .archive - copying files cannot add it.'
    Write-Note 'If names/descriptions look stale in game, re-pack and deploy again.'
}

# ------------------------------------------------------------------ package
if ($Package) {
    Write-Step "Packaging release zip into: $OutDir"
    $stage = Join-Path $OutDir "stage\$modName"
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }

    $archiveStage = Join-Path $stage 'archive\pc\mod'
    $tweakStage   = Join-Path $stage "r6\tweaks\$modName"
    New-Item -ItemType Directory -Path $archiveStage -Force | Out-Null
    New-Item -ItemType Directory -Path $tweakStage   -Force | Out-Null

    foreach ($a in $archives) {
        Copy-Item -LiteralPath $a.FullName -Destination (Join-Path $archiveStage $a.Name) -Force
    }
    if ($xl) {
        Copy-Item -LiteralPath $xl.FullName -Destination (Join-Path $archiveStage "$modName.archive.xl") -Force
    }
    Copy-Item -Path (Join-Path $tweakSrc '*') -Destination $tweakStage -Force

    $readme = Join-Path $repoRoot 'README.md'
    if (Test-Path -LiteralPath $readme) {
        Copy-Item -LiteralPath $readme -Destination (Join-Path $stage 'README.md') -Force
    }

    $zip = Join-Path $OutDir "$modName.zip"
    if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }
    Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zip -CompressionLevel Optimal

    $sizeMb = [math]::Round((Get-Item -LiteralPath $zip).Length / 1MB, 2)
    Write-Ok "zip     : $zip ($sizeMb MB)"
    if ($sizeMb -gt 300) {
        Write-Note 'Over 300 MB usually means raw textures / .blend files were packed by mistake.'
    }
}

Write-Host ''
Write-Host 'Done.' -ForegroundColor Green
