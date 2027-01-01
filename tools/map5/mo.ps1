param($f,$cho=75)
# Mỗi lúc chỉ một Studio được đăng nhập: dùng chung khóa với tools/autotest.ps1, giữ tới khi cửa sổ này đăng nhập xong
$e="C:\Users\User\AppData\Local\Roblox\Versions\version-0f7d2691d8c34f57\RobloxStudioBeta.exe"
for ($i=0; $i -lt 60; $i++) { $r=(Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB; $n=@(Get-Process RobloxStudioBeta -EA SilentlyContinue).Count; if ($r -ge 9 -and $n -lt 3) { break }; Start-Sleep 10 }
if ($r -lt 9 -or $n -ge 3) { "CHUA MO: RAM $r GB, $n cua so"; exit 1 }
$k = New-Object Threading.Mutex $false, 'SuongAmMoStudio'; try { $g = $k.WaitOne(300000) } catch [Threading.AbandonedMutexException] { $g = $true }
if (-not $g) { throw 'Studio khác chưa đăng nhập xong, không mở thêm' }
$t = Get-Date; $p = Start-Process $e -ArgumentList "`"$PWD\$f`"" -PassThru; $xong = $false
while (((Get-Date) - $t).TotalSeconds -lt 90) { Start-Sleep 2
  foreach ($l in Get-ChildItem "$env:LOCALAPPDATA\Roblox\logs\*Studio*.log" | ? { $_.LastWriteTime -ge $t }) { $s = New-Object IO.StreamReader ([IO.File]::Open($l.FullName,'Open','Read','ReadWrite')); $x = $s.ReadToEnd(); $s.Close(); if ($x.Contains($f) -and $x -match 'login \[end\]\[success\]') { $xong = $true } }
  if ($xong) { break } }
$k.ReleaseMutex(); if (-not $xong) { "CHUA DANG NHAP"; exit 1 }
$con = $cho - ((Get-Date) - $t).TotalSeconds; if ($con -gt 0) { Start-Sleep $con }; $p.Id
