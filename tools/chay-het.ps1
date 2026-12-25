# Chay nhieu phan autotest noi duoi nhau: tools\chay-het.ps1 chayA1,chayB [-ChoSec 6]
# Mo 2 cua so, moi cua so 1 nhom (dung qua 2 Studio cung luc: may 16 GB het RAM).
param([string[]]$Phan, [int]$ChoSec = 0, [int]$TimeoutSec = 150)
Start-Sleep -Seconds $ChoSec
foreach ($p in ($Phan -join ',').Split(',')) { powershell -NoProfile -File "$PSScriptRoot\autotest.ps1" -Phan $p -TimeoutSec $TimeoutSec | Select-String 'FAIL|DONE' }
