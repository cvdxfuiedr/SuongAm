# Kiểm cú pháp -> test luật -> dựng SuongAm.rbxlx
$ErrorActionPreference = 'Stop'
$proj = Split-Path $PSScriptRoot -Parent
foreach ($f in Get-ChildItem "$proj\src" -Recurse -Filter '*.luau') {
    & 'D:\tools\luau\luau-compile.exe' --binary $f.FullName > $null
    if ($LASTEXITCODE -ne 0) { throw "loi cu phap: $($f.FullName)" }
}
# moi spec 1 tien trinh, chay cung luc; in het ket qua roi moi bao loi
New-Item -ItemType Directory -Force "$proj\tmp\spec" | Out-Null
$chay = foreach ($t in Get-ChildItem "$proj\tests" -Filter '*.spec.luau') {
    $p = Start-Process 'D:\tools\luau\luau.exe' -ArgumentList "`"$($t.FullName)`"" -NoNewWindow -PassThru -RedirectStandardOutput "$proj\tmp\spec\$($t.Name).txt" -RedirectStandardError "$proj\tmp\spec\$($t.Name).loi.txt"
    $null = $p.Handle # khong giu handle thi ExitCode bi rong
    @{ Ten = $t.Name; P = $p }
}
$hong = @()
foreach ($c in $chay) {
    $c.P.WaitForExit()
    Get-Content "$proj\tmp\spec\$($c.Ten).txt", "$proj\tmp\spec\$($c.Ten).loi.txt" -Encoding UTF8
    if ($c.P.ExitCode -ne 0) { $hong += $c.Ten }
}
if ($hong) { throw "test FAIL: $($hong -join ', ')" }
& 'D:\tools\rojo\rojo.exe' build "$proj\default.project.json" -o "$proj\SuongAm.rbxlx"
if ($LASTEXITCODE -ne 0) { throw 'rojo build loi' }
Write-Host "OK -> $proj\SuongAm.rbxlx"
