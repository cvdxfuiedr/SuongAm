# Autotest trong Studio, chay tren desktop an + tat tieng. Chi dong dung Studio do script nay mo.
# -Phan don0 | don150 | danh: chay 1 phan. Cac phan chay song song duoc (moi phan 1 place, 1 log rieng).
# -Nguoi 2: test nhieu nguoi that (them 1 server + 2 may khach, ton RAM: chi chay 1 cai, dung mo Studio khac).
param([int]$TimeoutSec = 150, [string]$Phan = '', [int]$ChoSec = 0, [switch]$Chup, [int]$Nguoi = 0, [switch]$Hien)
$man = if ($Hien) { 'Default' } else { "suongam-autotest$Phan" } # -Hien: mo Studio ngay tren man hinh cho nguoi dung ngoi xem, mac dinh la desktop an
Start-Sleep -Seconds $ChoSec # mo lech nhau khi chay nhieu phan
$ErrorActionPreference = 'Stop'
$proj = Split-Path $PSScriptRoot -Parent
$studio = Get-ChildItem 'D:\Roblox\Versions' -Recurse -Filter RobloxStudioBeta.exe | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
Add-Type -Path "$PSScriptRoot\hiddendesk.cs"
if ($Chup) { Add-Type -Path "$PSScriptRoot\grab.cs" -ReferencedAssemblies System.Drawing; $anh = "$proj\tmp\chup$Phan"; New-Item -ItemType Directory -Force $anh | Out-Null; Remove-Item "$anh\*.jpg" -ErrorAction SilentlyContinue }
$daChup = @{} # test in ra '[AUTOTEST] CHUP <ten>' thi chup 1 tam
$j = Get-Content "$proj\default.project.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$j.name = 'SuongAmAutoTest'
$thuoc = [ordered]@{ Phan = $Phan }; if ($Nguoi -gt 0) { $thuoc.SoNguoi = $Nguoi }
if ($Phan -cmatch 'CT$') { $thuoc.Boss = 'CoThuTro' } elseif ($Phan -cmatch 'NH$') { $thuoc.Boss = 'NuHoangGuong' } elseif ($Phan -cmatch 'CX$') { $thuoc.Boss = 'CapChoXich' } elseif ($Phan -cmatch 'DL$') { $thuoc.Boss = 'MeDamLay' } elseif ($Phan -cmatch 'QB$') { $thuoc.Boss = 'QuyDaBao' } elseif ($Phan -cmatch 'VS$') { $thuoc.Boss = 'VuaSuong' } elseif ($Phan -cmatch 'LT$') { $thuoc.Boss = 'LaoTuong' } elseif ($Phan -cmatch 'LD$') { $thuoc.Boss = 'LaoLaiDoChim' } elseif ($Phan -cmatch 'CN$') { $thuoc.Boss = 'ChuaNaiBaBong' } # don0CT, don150NH: tran rieng voi boss moi. anhCX, anhDL: chi dung canh chup hinh
# Nhieu nguoi = 4 Studio mot luc, may 16 GB khong ganh noi Map 1 day du: bo canh trang tri (Map1_Canh), giu Terrain, moc, luat.
if ($Nguoi -gt 0) { $j.tree.Workspace.Map1 = [ordered]@{ '$className' = 'Folder' } }
$req = [ordered]@{ '$className' = 'StringValue'; '$attributes' = $thuoc; '$properties' = [ordered]@{ Value = [string](Get-Date).Ticks } }
$j.tree | Add-Member -NotePropertyName ServerStorage -NotePropertyValue ([ordered]@{ AutoTestRequest = $req }) -Force
$j.tree.StarterPlayer.StarterPlayerScripts | Add-Member -NotePropertyName AutotestMute -NotePropertyValue ([ordered]@{ '$path' = 'tools/AutotestMute.client.luau' }) -Force
$rieng = if ($Phan -in 'chayMap2Y', 'chayMap3Y') { 'chayNhe' } elseif ($Phan -in 'chayMap2L', 'chayMap3L') { 'chayYeu' } elseif ($Phan -in 'chayMap1CQ', 'chayPhongAn') { 'chayCoQuan' } elseif ($Phan -eq 'chayMap2M') { 'chayBD' } else { $Phan } # hai bai co quan tren Map 1 dung chung tay chan voi chayCoQuan
if (Test-Path "$proj\tools\Autotest_$rieng.client.luau") { $j.tree.StarterPlayer.StarterPlayerScripts | Add-Member -NotePropertyName AutotestRieng -NotePropertyValue ([ordered]@{ '$path' = "tools/Autotest_$rieng.client.luau" }) -Force } # tay chan phia client cua rieng phan nay, chi co trong place test
if ($Phan -eq 'chayRung') { foreach ($f in 'art/Map2_Canh.rbxm', 'tmp/Map2_Canh.rbxm') { if (Test-Path "$proj\$f") { $j.tree.ServerStorage['DoThu'] = [ordered]@{ '$path' = $f }; break } } } # mau co quan rung lay tu file map 2 (nhanh do-hoa), chi nam trong place test
[IO.File]::WriteAllText("$proj\autotest$Phan.project.json", ($j | ConvertTo-Json -Depth 20), (New-Object Text.UTF8Encoding $false))
if ($Phan -like 'chayMap2?') { Push-Location $proj; node tools/ghep-map2.mjs "autotest$Phan.project.json" "autotest$Phan.project.json" art; Pop-Location; if ($LASTEXITCODE -ne 0) { throw 'ghep Map 2 loi' } } # choi that tren Map 2
if ($Phan -clike 'chayMap3*') { $duoi = 'rbxl'; Push-Location $proj; node tools/ghep-map3.mjs "autotest$Phan.project.json" "autotest$Phan.project.json" art; Pop-Location } # choi that tren Map 3
& 'D:\tools\rojo\rojo.exe' build "$proj\autotest$Phan.project.json" -o "$proj\AutoTest$Phan.rbxl"
if ($LASTEXITCODE -ne 0) { throw 'rojo build loi' }
$out = "$proj\tmp\autotest$Phan.txt"; Remove-Item $out -ErrorAction SilentlyContinue
# Hai Studio cung dang nhap mot luc thi gianh nhau phien, cai thua xoa luon dang nhap cua may (da bi 2026-12-25).
# Nen tung cai mot: giu khoa toi khi Studio nay dang nhap xong.
$khoa = New-Object Threading.Mutex $false, 'SuongAmMoStudio'
try { $giu = $khoa.WaitOne(90000) } catch [Threading.AbandonedMutexException] { $giu = $true }
if (-not $giu) { throw 'Studio truoc chua dang nhap xong sau 90 giay, khong mo them' }
$start = Get-Date
$id = [HbttDesk.Hidden]::Start($studio, "`"$proj\AutoTest$Phan.rbxl`"", $man)
$p = Get-Process -Id $id
$con = @{}; $itRam = 99; $can = 0; $nhip = 0 # tien trinh con (server + may khach) cua dung Studio nay
function Get-Con {
    $all = @(Get-CimInstance Win32_Process -Filter "Name='RobloxStudioBeta.exe'")
    foreach ($k in 1..3) { foreach ($x in $all) { if ($x.ParentProcessId -eq $id -or $con[[int]$x.ParentProcessId]) { $con[[int]$x.ProcessId] = 1 } } }
}
try {
    $log = $null; $done = $false
    while (((Get-Date) - $start).TotalSeconds -lt $TimeoutSec) {
        Start-Sleep -Seconds 1
        if ($Nguoi -gt 0) {
            Get-Con
            $ram = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
            if ($ram -lt $itRam) { $itRam = $ram }
            # Studio goc chi ngoi cho: ep nha RAM. Van can duoi 0,7 GB lien 4 nhip thi thoi, khong lam do may
            if ($con.Count -and ($nhip++ % 4) -eq 0) { [HbttDesk.Hidden]::Trim($id) }
            if ($ram -lt 0.7) { $can++ } else { $can = 0 }
            if ($can -ge 4 -or $ram -lt 0.35) { Write-Host ('HET RAM, dung test: {0:N2}' -f $ram); break }
        }
        if ($Nguoi -eq 0) { $ram = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB; if ($ram -lt $itRam) { $itRam = $ram }; if ($ram -lt 0.6) { $can++ } else { $can = 0 }; if ($can -ge 5) { Write-Host ("HET RAM, dung test: {0:N2}" -f $ram); break } } # dang mo game khac thi nhuong may
        if (-not $log) { $log = Get-ChildItem 'D:\Roblox\logs' -Filter '*Studio*.log' | Where-Object CreationTime -gt $start.AddSeconds(-2) | Where-Object { (Get-Content $_.FullName -Raw -Encoding UTF8) -match "AutoTest$Phan\.rbxl" } | Select-Object -First 1; if (-not $log -and ((Get-Date) - $start).TotalSeconds -gt 45) { break }; continue }
        $txt = Get-Content $log.FullName -Raw -Encoding UTF8
        if ($Chup) { foreach ($m in [regex]::Matches($txt, '\[AUTOTEST\] CHUP (\S+)')) { $ten = $m.Groups[1].Value; if (-not $daChup[$ten]) { $daChup[$ten] = 1; $kq = [HbttGrab.G]::Shot($man, $id, "$anh\$ten.jpg"); Write-Host "$ten $kq" } } }
        if ($giu -and $txt -match 'login \[end\]\[success\]') { $khoa.ReleaseMutex(); $giu = $false }
        if ($txt -match 'login \[end\]\[failure\]|show login dialog \[start\]') { Write-Host 'FAIL: Studio chua dang nhap Roblox. Mo Studio, dang nhap roi chay lai'; break }
        if ($txt -match '\[AUTOTEST\] Plugin: Play test k') { $done = $true; break }
        if ($p.HasExited) { break }
    }
    $lines = @()
    # nhieu nguoi: moi tien trinh 1 log, gom het
    $logs = if ($Nguoi -gt 0) { @(Get-ChildItem 'D:\Roblox\logs' -Filter '*Studio*.log' | Where-Object CreationTime -gt $start.AddSeconds(-2) | ForEach-Object FullName) } elseif ($log) { @($log.FullName) } else { @() }
    if ($logs.Count) { $lines = Select-String -Path $logs -Pattern '\[AUTOTEST\]|\[DO HOA\]|\[KHO HINH\]|Stack Begin|Error: (ServerScriptService|ReplicatedStorage|Players)|is not a valid member|attempt to' -Encoding UTF8 | Where-Object { $_.Line -notmatch $(if ($Nguoi -gt 0) { 'AssetProvider|fonts/families|Redundant Flag|Stack Begin' } else { 'AssetProvider|fonts/families|Redundant Flag' }) } | ForEach-Object { $_.Line -replace '^.*?\[FLog::\w+\]\s*', '' } }
    if (-not ($lines -match 'KẾT QUẢ:')) { $done = $false; $lines += 'FAIL: khong co dong ket qua, test chua chay' }
    $lines += ("DONE={0} sau {1:N0}s LOG={2} RAM trong thap nhat {3:N1} GB" -f $done, ((Get-Date) - $start).TotalSeconds, $(if ($logs.Count) { $logs -join ' ' } else { 'khong co' }), $itRam)
    if ($Nguoi -gt 0) { $lines += ("RAM trong thap nhat {0:N1} GB, {1} tien trinh con" -f $itRam, $con.Count) }
    [IO.File]::WriteAllLines($out, $lines, (New-Object Text.UTF8Encoding $false)); $lines
} finally {
    if ($Nguoi -gt 0) { Get-Con; foreach ($c in @($con.Keys)) { Stop-Process -Id $c -Force -ErrorAction SilentlyContinue } }
    if (-not $p.HasExited) { Stop-Process -Id $id -Force }
    if ($giu) { $khoa.ReleaseMutex() }
}
