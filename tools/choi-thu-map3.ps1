# Dung place choi thu Map 3: ChoiThuMap3.rbxl o thu muc cha cua repo (doi cho bang -Ra). Cach choi: docs/choi-thu-map3.md
param([string]$Ra = '')
$ErrorActionPreference = 'Stop'
$proj = Split-Path $PSScriptRoot -Parent
if (-not $Ra) { $Ra = Join-Path (Split-Path $proj -Parent) 'ChoiThuMap3.rbxl' }
Push-Location $proj
try {
    node tools/ghep-map3.mjs default.project.json choi-thu-map3.project.json art
    if ($LASTEXITCODE -ne 0) { throw 'ghep Map 3 loi' }
    & 'D:\tools\rojo\rojo.exe' build choi-thu-map3.project.json -o $Ra
    if ($LASTEXITCODE -ne 0) { throw 'rojo build loi' }
} finally { Remove-Item choi-thu-map3.project.json -ErrorAction SilentlyContinue; Pop-Location }
Write-Host "OK -> $Ra"
