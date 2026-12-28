# Bước 11, nối Map 1: việc còn lại (28/12/2026)

Đã ghép `map1-ban-cuoi` tới 2a89371. Trận 1 người và 2 người đi trọn từ ngày 1 tới tổng kết.

## Kết quả thử ngày 28/12 (Studio chạy ẩn, trên bản đã ghép)
- Đạt hết: chayM1 77, chayBaMon 42, chayHack 40, chayMo 90, chayMap1CQ 74, chayPhongAn 31, chayMap 32, don0LT 58, chaySK 39, chayDo9 96, chayCoQuan 38, chayTui 20, chayCanh 45, chayLinh2 68, chayLinhMoi 42, chayGacChuong 17, chayDoLang 18, chayChat 39, chayTN 12, chayUi 35, chayBD 35, chayC 18, danh 43, tranB 46, tranC 15, chayDuong 9, anhM1 3, chayA2 12.
- 2 người: chayN1 26, chayN2 19, chayDoN2 10, chayN5 21, tranN 28. Máy 16 GB không gánh nổi 4 Studio với Map 1 đủ hình nên `autotest.ps1 -Nguoi 2` tự bỏ cảnh trang trí (giữ đất, mốc, luật). **Chưa thử 2 người trên Map 1 đủ hình.**
- Tính toán: 74 bài, chỉ `dong-tac` hỏng 2 mục, thiếu động tác bên hình (xem cuối trang).

## Còn lại
1. `chayNap`: lúc vào trận máy khách có 1 khung 116-132 ms (ngưỡng 100). Đo trong Studio ẩn chỉ 15 khung/giây nên cần đo lại trên máy thật.
2. Nhìn bằng mắt trong Studio: ánh sáng, đêm boss, màu sương, sảnh. Rồi điện thoại thật.
3. Map 2 của người vẽ ở `origin/map2-ban-cuoi`: chưa đụng tới.

## Khi ghép, giữ các ý này
**Run.luau**
- `ground` dò bằng `MatDat.list()`, bỏ khối không va chạm. `startCF`, `campCF` dò từ mốc + 12.
- `findGate`: có `Map1` thì chỉ giữ TamSan, DiemBoss, DiemNguoi của `SanDau`, rồi gọi `VongSan.build`.
- `setGate` phải gọi `VongSan.set(not open)`: mất dòng này thì đêm người và boss ra khỏi sân được.
- `outdoor`: `CASTLE` 640, dùng `Dat.gan`. Bản của người vẽ thêm tham số `wide` (chỗ trống cho chuông lớn), phải đưa vào bản mới.
- `bagAt`: túi rơi đúng tầng đang đứng. `wakeCF`: dậy cạnh trụ chuông, ngoài bệ đá.

**Loot.luau**
- `groundY` lấy từ `MatDat`, trừ `DiaDiem`.
- `build(..., bare)`: map có sẵn hình thì chỉ đặt chỗ bấm tàng hình (trụ chuông, nhà nguyện, lò rèn).
- `K.chestKey(seed, name, kieu)`: đã bỏ tham số thứ tư.

**CanhGac.luau**
- Quân trong thành theo thuộc tính `Doi`; boss nhỏ `B.small(seed, i, khu, con)` (thuộc tính `Con` của mốc luôn thắng); boss ngoài map `B.field(seed, days)`.
- Đã bỏ bọ, boss hầm, `CanhGac.beaten`. Giữ `Loot.gainTe` của người vẽ cho boss ngoài map.

## Chờ chủ dự án duyệt
- Mỗi trận chỉ 3 trong 7 nhà nguyện có đèn (thêm nữa thì thừa bình so với mức boss được cân).
- Rương giấu chìa: gỗ 0, quý 8%, lâu đài 10%.
- Đá mài: đội trưởng 40%; rương bậc 1, 2, 3 là 0, 9%, 13%.
- Theo 37 trại người vẽ ghi quân (ít đội trưởng, ít lính hơn): lính thường cho Đốm Sáng nhiều hơn khoảng 15%, đội trưởng 150 (trước 120), boss nhỏ 170 như cũ.
- Chó trong đội quân của thành giờ đúng là chó (`ChoTro`), trước là thêm một lính giáp.
- Bàn thờ dời từ z = 72 ra z = 82: chỗ cũ đụng trại nghỉ, mà trại nghỉ phải nằm ngoài vòng sương đêm.

## Nhắn người vẽ (x, z)
- Sân boss 6 (637, 867): vật cản từ bán kính 104, tới 140 thì kín gần nửa vòng. Sân boss 2 (1294, -1264): vướng nhẹ ở bán kính 132.
- Cầu thu phí thấp, xe tang cao 7 không lọt: (1125..1148, 1240), (876..899, 1280), (793, 1294).
- Trụ đá giữa ngã ba (-250, -960) chắn đường xe.
- Đồi viền cao 80 tới 140 nằm trong viền: (1560, 1489), (-10, -1686).
- Mỏ đá quanh (930, -560), cao -25: hình đá nhô hơn khối chặn khoảng 2 stud.
- `art/DongTac`: thiếu Quạ Chân Sắt, Lão Tướng; Kẻ Gác Chuông lệch 26 độ ở QuetVong, tay phải.
- `art/GiaoDien`: thiếu icon `DiaDiem_Trai`, `DiaDiem_BossNho`, `DiaDiem_LaiBuon`. `art/NhanVat`: thiếu 4 nhân vật.
