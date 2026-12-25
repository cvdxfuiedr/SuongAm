# Kiểm cú pháp -> test luật -> dựng SuongAm.rbxlx
$ErrorActionPreference = 'Stop'
$proj = Split-Path $PSScriptRoot -Parent
foreach ($f in Get-ChildItem "$proj\src" -Recurse -Filter '*.luau') {
    & 'D:\tools\luau\luau-compile.exe' --binary $f.FullName > $null
    if ($LASTEXITCODE -ne 0) { throw "loi cu phap: $($f.FullName)" }
}
foreach ($t in Get-ChildItem "$proj\tests" -Filter '*.spec.luau') {
    & 'D:\tools\luau\luau.exe' $t.FullName
    if ($LASTEXITCODE -ne 0) { throw "test FAIL: $($t.Name)" }
}
& 'D:\tools\rojo\rojo.exe' build "$proj\default.project.json" -o "$proj\SuongAm.rbxlx"
if ($LASTEXITCODE -ne 0) { throw 'rojo build loi' }
Write-Host "OK -> $proj\SuongAm.rbxlx"
