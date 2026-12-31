# Bước 11, nối Map 1 và Map 2: việc còn lại (30/12/2026)

Đã ghép `map1-ban-cuoi`, `co-quan`, `map2-ban-cuoi` (0abf661), `tran-ngan` (858f982). Trận 1 người và 2 người trên Map 1 đi trọn từ ngày 1 tới tổng kết.

## Ghép Map 2 và trận ngắn (30/12)
- Mỗi file game chạy một map. `default.project.json` là Map 1, `tools/ghep-map2.mjs` đổi sang Map 2 (bỏ `Map1`, thêm `Map2`, trời, thời tiết, `MapSo = 2`).
- Code nào khác nhau giữa hai map thì hỏi `RunConfig.MAP`. **Map 1 giữ nguyên code buoc-11**, nhánh `MAP == 2` là phần thêm.
- Danh sách đất, tường chỉ còn một chỗ: `Shared/MatDat` (`Nen` chỉ là tên cũ trỏ về đó). Máy khách dùng `DatNen.ray`. Map mới thì thêm tên thư mục vào `MatDat.TEN`.
- `DatDung` (chỗ đứng, viền, đáy) có số riêng cho Map 2: viền vuông 1.700, dò quanh tầng 0 lệch tối đa 18, đáy -75.
- `CanhGac`: mốc `BossNho` ghi tên con ở `Con` (Map 1) hoặc `Loai` (Map 2), tên sai thì báo ở Output.
- Bản đồ (`BanDoLogic`): Map 2 vẽ từ `BoCucLogic.NET` và `vung`, chưa có tên khu, chưa có nền cao thấp.
- Số trên Map 2 đổi theo Map 1 cho hai map cùng thang: `R0` 2.600 (trước 2.560), sát thương sương. `R2` của Map 2 vẫn 140.

## Kết quả thử bản ghép ngày 30/12 (Studio chạy ẩn, 1 người)
- Map 1: chayM1 77, chayHack 40, chayMap1CQ 74, chayPhongAn 31, chayMap 32, chayBD 35, chayUi 35, chayCanh 45, chaySK 39, chayLinhMoi 48, chayDo9 96, tranB 46. `chayNap` 7/8, vẫn khung khựng lúc vào trận như trước.
- Map 2: chayMap2A 52, B 52, C 11 (đi trọn một ngày), D 7, E 34, N 10, M 8 (bản đồ), chayRung 68, chayQuaiRung 103, chayNai 21.
- Trận ngắn, vào lại, đo người chơi: tranNgan 43, tranVaoLai 34, tranDoLuong 18.
- Lỗi do ghép, đã sửa: Map 1 cho vòng quái nghỉ khi hết quái, làm bẫy và xác sắp nổ của Map 2 đứng im (`Mobs.step`).
- Tính toán: 93 bài, chỉ `dong-tac` hỏng 2 mục vì `art/DongTac.rbxm` còn trống.
- Hai người thật (2 máy khách): chayN1 26, tranN 28.


## Kết quả thử ngày 28/12 (Studio chạy ẩn, trên bản đã ghép)
- Đạt hết: chayM1 77, chayBaMon 42, chayHack 40, chayMo 90, chayMap1CQ 74, chayPhongAn 31, chayMap 32, don0LT 58, chaySK 39, chayDo9 96, chayCoQuan 38, chayTui 20, chayCanh 45, chayLinh2 68, chayLinhMoi 42, chayGacChuong 17, chayDoLang 18, chayChat 39, chayTN 12, chayUi 35, chayBD 35, chayC 18, danh 43, tranB 46, tranC 15, chayDuong 9, anhM1 3, chayA2 12.
- 2 người: chayN1 26, chayN2 19, chayDoN2 10, chayN5 21, tranN 28. Máy 16 GB không gánh nổi 4 Studio với Map 1 đủ hình nên `autotest.ps1 -Nguoi 2` tự bỏ cảnh trang trí (giữ đất, mốc, luật). **Chưa thử 2 người trên Map 1 đủ hình.**
- Tính toán: 74 bài, chỉ `dong-tac` hỏng 2 mục, thiếu động tác bên hình (xem cuối trang).

## Còn lại
1. `chayNap`: lúc vào trận máy khách có 1 khung 116-132 ms (ngưỡng 100). Đo trong Studio ẩn chỉ 15 khung/giây nên cần đo lại trên máy thật.
2. Nhìn bằng mắt trong Studio: ánh sáng, đêm boss, màu sương, sảnh. Rồi điện thoại thật.
3. Map 2: chưa thử 2 người, chưa thử điện thoại, trùm trận ngắn mới cân bằng mô phỏng theo Map 1.
4. Map 3 "Đầm Chuông Chìm" ở `origin/map3-ban-cuoi`: có hình quái và boss, chờ duyệt, chưa nối.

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
**Đã làm hết ngày 31/12/2026**, nằm ở `map1-ban-cuoi`. Xem `docs/viec-cho-ban-code-map1.md` và `docs/map1-sua-buoc-11.md`. Danh sách cũ giữ lại để tra:
- Sân boss 6 (637, 867): vật cản từ bán kính 104, tới 140 thì kín gần nửa vòng. Sân boss 2 (1294, -1264): vướng nhẹ ở bán kính 132.
- Cầu thu phí thấp, xe tang cao 7 không lọt: (1125..1148, 1240), (876..899, 1280), (793, 1294).
- Trụ đá giữa ngã ba (-250, -960) chắn đường xe.
- Đồi viền cao 80 tới 140 nằm trong viền: (1560, 1489), (-10, -1686).
- Mỏ đá quanh (930, -560), cao -25: hình đá nhô hơn khối chặn khoảng 2 stud.
- `art/DongTac`: thiếu Quạ Chân Sắt, Lão Tướng; Kẻ Gác Chuông lệch 26 độ ở QuetVong, tay phải.
- `art/GiaoDien`: thiếu icon `DiaDiem_Trai`, `DiaDiem_BossNho`, `DiaDiem_LaiBuon`. `art/NhanVat`: thiếu 4 nhân vật.
