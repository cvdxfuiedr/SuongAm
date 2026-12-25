# Autotest trong Studio, chay tren desktop an + tat tieng. Chi dong dung Studio do script nay mo.
# -Phan don0 | don150 | danh: chay 1 phan. Cac phan chay song song duoc (moi phan 1 place, 1 log rieng).
param([int]$TimeoutSec = 150, [string]$Phan = '', [int]$ChoSec = 0, [switch]$Chup)
Start-Sleep -Seconds $ChoSec # mo lech nhau khi chay nhieu phan
$ErrorActionPreference = 'Stop'
$proj = Split-Path $PSScriptRoot -Parent
$studio = Get-ChildItem 'D:\Roblox\Versions' -Recurse -Filter RobloxStudioBeta.exe | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
Add-Type -Path "$PSScriptRoot\hiddendesk.cs"
if ($Chup) { Add-Type -Path "$PSScriptRoot\grab.cs" -ReferencedAssemblies System.Drawing; $anh = "$proj\tmp\chup$Phan"; New-Item -ItemType Directory -Force $anh | Out-Null; Remove-Item "$anh\*.jpg" -ErrorAction SilentlyContinue }
$daChup = @{} # test in ra '[AUTOTEST] CHUP <ten>' thi chup 1 tam
$j = Get-Content "$proj\default.project.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$j.name = 'SuongAmAutoTest'
$req = [ordered]@{ '$className' = 'StringValue'; '$attributes' = [ordered]@{ Phan = $Phan }; '$properties' = [ordered]@{ Value = [string](Get-Date).Ticks } }
$j.tree | Add-Member -NotePropertyName ServerStorage -NotePropertyValue ([ordered]@{ AutoTestRequest = $req }) -Force
$j.tree.StarterPlayer.StarterPlayerScripts | Add-Member -NotePropertyName AutotestMute -NotePropertyValue ([ordered]@{ '$path' = 'tools/AutotestMute.client.luau' }) -Force
[IO.File]::WriteAllText("$proj\autotest$Phan.project.json", ($j | ConvertTo-Json -Depth 20), (New-Object Text.UTF8Encoding $false))
& 'D:\tools\rojo\rojo.exe' build "$proj\autotest$Phan.project.json" -o "$proj\AutoTest$Phan.rbxlx"
if ($LASTEXITCODE -ne 0) { throw 'rojo build loi' }
$out = "$proj\tmp\autotest$Phan.txt"; Remove-Item $out -ErrorAction SilentlyContinue
$start = Get-Date
$id = [HbttDesk.Hidden]::Start($studio, "`"$proj\AutoTest$Phan.rbxlx`"", "suongam-autotest$Phan")
$p = Get-Process -Id $id
try {
    $log = $null; $done = $false
    while (((Get-Date) - $start).TotalSeconds -lt $TimeoutSec) {
        Start-Sleep -Seconds 1
        if (-not $log) { $log = Get-ChildItem 'D:\Roblox\logs' -Filter '*Studio*.log' | Where-Object CreationTime -gt $start.AddSeconds(-2) | Where-Object { (Get-Content $_.FullName -Raw -Encoding UTF8) -match "AutoTest$Phan\.rbxlx" } | Select-Object -First 1; if (-not $log -and ((Get-Date) - $start).TotalSeconds -gt 45) { break }; continue }
        $txt = Get-Content $log.FullName -Raw -Encoding UTF8
        if ($Chup) { foreach ($m in [regex]::Matches($txt, '\[AUTOTEST\] CHUP (\S+)')) { $ten = $m.Groups[1].Value; if (-not $daChup[$ten]) { $daChup[$ten] = 1; $kq = [HbttGrab.G]::Shot("suongam-autotest$Phan", $id, "$anh\$ten.jpg"); Write-Host "$ten $kq" } } }
        if ($txt -match '\[AUTOTEST\] Plugin: Play test k') { $done = $true; break }
        if ($p.HasExited) { break }
    }
    $lines = @()
    if ($log) { $lines = Select-String -Path $log.FullName -Pattern '\[AUTOTEST\]|\[DO HOA\]|Stack Begin|Error: (ServerScriptService|ReplicatedStorage|Players)|is not a valid member|attempt to' -Encoding UTF8 | Where-Object { $_.Line -notmatch 'AssetProvider|fonts/families|Redundant Flag' } | ForEach-Object { $_.Line -replace '^.*?\[FLog::\w+\]\s*', '' } }
    if (-not ($lines -match 'KẾT QUẢ:')) { $done = $false; $lines += 'FAIL: khong co dong ket qua, test chua chay' }
    $lines += ("DONE={0} sau {1:N0}s LOG={2}" -f $done, ((Get-Date) - $start).TotalSeconds, $(if ($log) { $log.FullName } else { 'khong co' }))
    [IO.File]::WriteAllLines($out, $lines, (New-Object Text.UTF8Encoding $false)); $lines
} finally { if (-not $p.HasExited) { Stop-Process -Id $id -Force } }
