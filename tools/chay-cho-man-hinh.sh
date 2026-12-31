# Chạy liền các bài thử đang chờ màn hình máy mở khóa. Gọi qua tools\chay-cho-man-hinh.cmd (bấm đúp được).
#   bash tools/chay-cho-man-hinh.sh [1|2|3|tat-ca]   nhóm 1: Map 3 | 2: Map 1, Map 2 | 3: một ngày theo giờ thật. Bỏ trống: 1 rồi 2
# Hai bài một lúc, chỉ mở Studio khi RAM trống từ 9 GB. Bài ba máy khách chạy một mình. Studio chạy ẩn, tự đóng.
# Kết quả gọn: tmp/ket-qua-cho-man-hinh.txt, chi tiết từng bài: tmp/autotest<bài>.txt
cd "$(dirname "$0")/.." || exit 1
mkdir -p tmp
PS=tools/autotest-may-nay.tam.ps1; [ -f $PS ] || PS=tools/autotest.ps1
RA=tmp/ket-qua-cho-man-hinh.txt
khoa() { [ "$(powershell.exe -NoProfile -c '@(Get-Process LogonUI -EA 0).Count' | tr -d '\r')" != 0 ]; }
ram() { powershell.exe -NoProfile -c '[int][math]::Floor((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB)' | tr -d '\r'; }
mot() { # bài:giây[:số người][:chup]
  IFS=: read -r P S N C <<< "$1"
  if khoa; then echo "$P | CHUA CHAY, man hinh dang khoa" >> $RA; return; fi
  for _ in $(seq 1 120); do [ "$(ram)" -ge 9 ] && break; sleep 5; done
  local them=(); [ -n "$N" ] && them=(-Nguoi "$N"); [ -n "$C" ] && them+=(-Chup)
  local nh=; case "$P" in chayMap3C | chayMap3G) nh=${NGAY:-3} ;; esac # ngày trôi nhanh gấp ba, nhóm 3 thì giờ thật
  NHANH=$nh powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PS" -Phan "$P" -TimeoutSec "$S" "${them[@]}" > /dev/null 2>&1
  local k; k=$(grep -a "KẾT QUẢ" "tmp/autotest$P.txt" | tail -1 | sed 's/.*QUẢ: //')
  { echo "$P | ${k:-KHONG RA KET QUA}"; grep -a "AUTOTEST\] FAIL" "tmp/autotest$P.txt" | sed 's/^\[AUTOTEST\]/   /' | cut -c1-200 | sort -u
    grep -ao 'LOG=.*' "tmp/autotest$P.txt" | sed 's/^LOG=//' | tr -d '\r' | sed 's/ \([A-Z]:\)/\n\1/g' | while read -r g; do # lỗi script nằm trong log Studio
      grep -aE "is not a valid member|attempt to (index|call|perform|compare|concat|iterate)" "$(cygpath "$g")"; done | sed 's/^[^ ]* */    LOI SCRIPT: /' | cut -c1-220 | sort -u | head -5; } >> $RA
}
hai() { # chia hai làn, bài kế tiếp vào làn nào rảnh trước
  local i=0
  for x in "$@"; do
    while [ "$(jobs -rp | wc -l)" -ge 2 ]; do sleep 2; done
    mot "$x" & i=$((i + 1)); [ $i -le 2 ] && sleep 20
  done
  wait
}
if khoa; then echo "Man hinh dang khoa, mo khoa roi chay lai."; exit 1; fi
date > $RA
case "${1:-}" in 1) G="1" ;; 2) G="2" ;; 3) G="3" ;; tat-ca) G="1 2 3" ;; *) G="1 2" ;; esac
for g in $G; do
  echo "== nhom $g" >> $RA
  case $g in
    1) hai chayMap3W:300 chayMap3N:260 chayMap3A:300 chayMap3B:300 chayMap3E:300 chayMap3K:200 chayMap3Q:300 chayMap3O:160 chayMap3T:120 chayCam:200::chup chayMap3D:300 chayMap3L:240 chayMap3C:400 chayMap3G:400 chayMap3V:200
       mot chayMap3H:280:3 ;;
    2) hai chayHack:240 chayBaMon:300 chayHom:160 chayMap2O:160 chayM1:300 chayCanh:300 chayMo:300 tranNgan:300 chayMap2C:400 chayMap2D:300 chayMap2E:300 chayMap:240 chayMap1CQ:300 tranH:300 chayLinh2:240 chayBossA:300 chayBossB:300 chayQuaiRung:300 chayNai:300 chaySK:240 ;;
    3) NGAY=1 hai chayMap3C:1300 ;;
  esac
done
echo XONG >> $RA; cat $RA
