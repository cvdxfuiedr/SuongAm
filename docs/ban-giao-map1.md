# Bàn giao Map 1 "Thành Chuông Câm"

> **Cập nhật 31/12/2026:** Map 1 đã nối vào game từ `buoc-11`, mục 2 và 4 bên dưới đã làm xong, giữ lại để tra. Việc còn lại cho bên code: `docs/viec-cho-ban-code-map1.md`.

Map mới 3.600 × 3.600 stud, thay cho bản đồ 2.400 cũ. Cách dựng lại từ đầu: `tools/map1/README.md`.

**Nhánh bản cuối:** `map1-ban-cuoi`. Nhánh này gộp đủ `buoc-10`, `do-hoa` (map, hình) và `co-quan` (code), chỉ cần lấy một nhánh này.

Game trên nhánh này **vẫn chạy map cũ**, Map 1 chưa nối: làm theo mục 2 và 4. Các số sau đã được duyệt ngày 28/12/2026:

- Gõ chuông làm choáng Kẻ Gác Chuông: đánh trúng 3 lần, choáng 2 giây, 2 lượt mỗi trận (`BossConfig.CHUONG`).
- Quạ Chân Sắt, Lão Tướng: mục 12 của `docs/hop-dong-co-quan.md`.
- Chuông lớn, Vật Tế: mục 13; sáu lọ Mỡ Đổi Chất: mục 3 của cùng tài liệu.
- Số quạ ở sáu trại: bảng ở mục 4.
- Quái của 37 trại, con đứng ở sáu chỗ boss nhỏ (trường `Con`), bốn hình vẽ lại: `docs/map1-quai-boss.md`.

**Bản xuất:** 30/12/2026, từ `XemMap1`, đã sửa sáu chỗ theo ghi chú bước 11 (`docs/map1-sua-buoc-11.md`). Ngày 31/12/2026 sửa thêm tường viền và một khe đá (`docs/map1-sua-quet-cheo.md`), chỉ đổi `Map1_Canh.rbxm`. Ngày 01/01/2027 mở lối tường sập phía tây (`docs/map1-tuong-tay.md`), đổi cả đất. Phải lấy lại cả `Map1_Canh.rbxm` và `Map1_Dat.rbxm`. Ngày 02/01/2027 thay toàn bộ khối chặn tàng hình để hết xuyên vật thể (`docs/map1-sua-xuyen-vat.md`), chỉ đổi `Map1_Canh.rbxm`.

## 1. Có những file gì

| File | Là gì | Nặng |
|---|---|---|
| `map/Map1.rbxl` | Place đủ cả map, mở bằng Studio là xem được | 36,2 MB |
| `art/Map1_Canh.rbxm` | Model `Map1`: mọi khối, cơ quan, phòng ẩn, thẻ, thuộc tính | 32,8 MB |
| `art/Map1_Dat.rbxm` | `Terrain`: đất, đường, nước, màu đất, mây | 3,3 MB |
| `art/Map1_ThoiTiet.rbxm`, `art/Map1_XaGan.rbxm` | Hai LocalScript của map | dưới 10 KB |
| `tools/map1/map1.project.json` | Mẫu Rojo, có sẵn thiết lập Streaming và ánh sáng | |

Bốn file `.rbxm` ghép lại bằng đúng `Map1.rbxl`. Game dựng bằng Rojo nên dùng bốn file đó; `Map1.rbxl` để mở ra xem.

## 2. Bỏ map vào game

Xem riêng map trước, từ thư mục gốc của repo:

    rojo build tools/map1/map1.project.json -o tmp/Map1.rbxl

Ghép vào game:

1. Trong `default.project.json`, chép hai mục `Terrain` và `Map1` của mẫu vào `Workspace`. Đường dẫn bỏ `../../`, còn `art/Map1_Dat.rbxm`, `art/Map1_Canh.rbxm`.
2. Bỏ mục `BanDo` cũ (`art/BanDoLon.rbxm`). Để cả hai thì hai bản đồ chồng lên nhau.
3. Chép `ThoiTiet` và `XaGan` vào `StarterPlayerScripts`.
4. Đổi `ModelStreamingBehavior` từ `Legacy` sang `Improved`; bốn số Streaming còn lại đã giống nhau.
5. Chép mục `Lighting` của mẫu. `server/Main.server.luau` đang đặt lại giờ, độ sáng, màu nền theo `AnhSang`, nên phải sửa cả chỗ đó, không thì trời không giống ảnh.
6. Làm mục 4 bên dưới. **Chưa làm mục đó thì trận không chạy**, vì code tìm `workspace.BanDo.Moc` mà map mới không có.

## 3. Script và thiết lập đi kèm

| Thứ | Vì sao cần |
|---|---|
| `ThoiTiet` | Mưa phùn, tro bay, chớp, tiếng mưa và sấm. Thiếu thì map vẫn chạy, chỉ mất thời tiết |
| `XaGan` | Đổi nhà xa sang bản nhẹ, máy cảm ứng còn bớt thêm đồ ở xa. Thiếu thì hình vẫn đúng nhưng nặng hơn nhiều |
| `StreamingEnabled`, tầm 96/400, `StreamOutBehavior = Opportunistic` | Thiếu thì càng chạy càng nặng |
| Thư mục `Loi`, `VaCham`, `Chan`; khối `Khung` trong cơ quan | Tàng hình nhưng là phần chặn người và mốc cơ quan. Đừng xóa |

Đã bỏ khỏi bản giao vì chỉ để đi thử:

- Script `ChuThu` (mặc giáp thử) và `KhachThu` (bảng dịch chuyển, chạy nhanh).
- `GiapThu`, hình trưng bày `TrumLai` ở sân boss 6, hai Model thừa ngoài map.
- Lính và boss trong `ServerStorage`: đã có riêng trong `art/*.rbxm`.
- `CharacterAutoLoads` trả về `true` (bản đi thử tắt).

Còn lại một `SpawnLocation` tàng hình ở `Map1.DiemVao` (18, 880) để bấm Play là đứng trên đường vào thành. Game tự đặt chỗ sinh thì xóa nó.

## 4. Việc bên code phải đổi

Tọa độ mọi điểm nằm trong `tools/map1/bo-cuc.json` (`x` sang đông, `z` xuống nam, tâm map là 0, 0; `cao` so với mặt phố).

### Nhánh `co-quan` đã làm xong, đừng làm lại

Đã nằm trong `map1-ban-cuoi`. Chi tiết: `docs/hop-dong-co-quan.md`.

- [x] Code cơ quan: cửa lối tắt, cần gạt, bẫy tên, tường nứt, đèn trụ, lính báo động, trời theo khu.
- [x] Phòng ẩn: tường giả vỡ được, 7 rương mở được, quái canh.
- [x] Hình mới của lính, boss nhỏ, Cặp Chó Xích, Kẻ Gác Chuông, Vua, Kỵ Sĩ: đã vào `default.project.json` và đứng trước hình cũ.
- [x] Tầm đòn Kẻ Gác Chuông khớp lưỡi hái.
- [x] Code Quạ Chân Sắt; chỗ đặt xem bảng bên dưới.
- [x] Code Lão Tướng, đã vào danh sách boss đêm cuối trong `NightConfig`.
- [x] Chuông lớn, sáu lọ Mỡ Đổi Chất, Vật Tế. Map đã đặt mốc chuông và chừa chỗ bàn thờ, xem mục "Chuông lớn, bàn thờ Vật Tế".
- [ ] Vòng cọc sáng quanh chuông lớn chưa hiện trên map này: `ringOn` trong `src/client/CoQuanView.luau` chỉ dò `BanDo`, `SanDau`. Thêm `"Terrain"` vào danh sách đó là đủ 28 cọc (đã thử trong bản sao).
- [x] `Mobs`, `ChongHack`, `MobView` nhận đất Terrain.

Còn phải làm: mọi mục từ đây tới hết phần 4.

### Mốc

Code đọc `workspace.BanDo.Moc`. Map mới chưa có thư mục mốc, phải sinh ra từ mảng `diem` của `bo-cuc.json`: 6 `SanBoss`, 6 `XuatPhat`, 37 `Trai`, 6 `BossNho`, 64 `Ruong`, 8 `LaiBuon`, 20 `TruChuong`, 7 `NhaNguyen`, 1 `LoRen`, 1 `TamBanDo`.

Mỗi điểm thành một Part tàng hình, neo, không va chạm:

- Tên là `loai` cộng số thứ tự trong loại đó, theo thứ tự trong file: `Trai1`, `Trai2`, `SanBoss1`... Riêng `TamBanDo` không có số.
- Vị trí là `x`, `cao`, `z`.
- Trường viết hoa chữ đầu (`Bac`, `Kieu`, `Khu`, `Co`, `Linh`, `Cho`, `Qua`) chép thành thuộc tính cùng tên. `ten`, `canh` chỉ để đọc.
- `Trai` và `BossNho` phải có thêm thuộc tính `O` (mã riêng từng mốc, ví dụ `T27`). Có `O` thì `CanhGac` thả quái dần khi có người tới. Thiếu `O` thì `Mobs` thả mọi trại ngay đầu ngày, chạm trần 60 con (`MAX_TOTAL`), và boss nhỏ không ra. `O` hiện do `BoCuc.addMark` gắn, mà phần đó phải tắt cho map này.
- `CanhGac` đang bốc ngẫu nhiên boss nhỏ. Muốn Vua ở nóc tháp và Kỵ Sĩ ở sân tập đứng đúng chỗ thì phải sửa chỗ chọn (`BossMapLogic.small`).

**Quạ Chân Sắt**: đã ghi `Qua` vào sáu trại ngoài thành trong `bo-cuc.json`, tổng 12 con. Số đã duyệt 28/12/2026. File map không đổi, không phải tải lại.

| Mốc | Chỗ | Lính, chó, quạ |
|---|---|---|
| `Trai27` | Chỗ ở của đao phủ, cạnh Gò Giá Treo Cổ | 2, 0, 3 |
| `Trai33` | Hố thiêu xác | 2, 0, 3 |
| `Trai34` | Chòi gác trong rừng cây khô | 2, 0, 2 |
| `Trai15` | Vườn Quả Chết | 2, 0, 2 |
| `Trai16` | Bãi mộ lính mới đắp | 2, 1, 1 |
| `Trai32` | Đoàn xe lương đổ, xác ngựa | 2, 1, 1 |

- Phải ghi đủ `Linh`, `Cho` cạnh `Qua`: chỉ ghi `Qua` thì code bỏ mức mặc định 2 lính 1 chó, trại còn mỗi quạ. Trại không ghi gì vẫn dùng mức mặc định, nhưng giờ cả 37 trại đều đã ghi.
- Bốn trại nhiều quạ bỏ con chó để khỏi bị dồn quá đông.
- Không đặt trong phố và trên tường thành: quạ đậu trên tường chưa lao xuống phố được.

Nhiều file còn dùng thẳng tên `workspace.BanDo`: `Run`, `DiChuyenMap`, `BoCuc`, `KhamPha`, `DiaDiem`, `CanhGac`, `SuKien`, `ChongHack`, `Loot`. Cách ít sửa nhất: Model `BanDo` chứa `Moc` và cho `Map1` vào trong.

### Cỡ map và vòng sương

| Chỗ | Đang là | Cần |
|---|---|---|
| `RunConfig.HALF`, `BoCucLogic.HALF` | 1200 | 1800. Viền chặn người ở khoảng 1.717 |
| `RunConfig.R0` (vòng lúc mở, phải trùm góc map) | 1720 | trên 2.550 |
| `RunConfig.R1`, `R2`, các mốc giờ, `PAIN` | theo map 2.400 | tính lại theo quãng chạy mới, cần chạy thử |
| `CASTLE = 190` trong `Run` | lâu đài nhỏ | tường thành mới xa tâm nhất khoảng 600 |

### Sân boss và chỗ xuất phát

| Số | Sân boss (x, z) | Xuất phát (x, z) |
|---|---|---|
| 1 | -1264, -1264 | -176, 1676 |
| 2 | 1294, -1264 | 1661, 221 |
| 3 | 1264, 1323 | 132, -1690 |
| 4 | -1289, 86 | -1676, 265 |
| 5 | 88, -1484 | 1661, -823 |
| 6 | 637, 867 | -1661, 1264 |

- Sáu sân đã dựng sẵn cảnh, lòng trống bán kính 140. `Run` đang dời `workspace.SanDau` tới mốc: phải chọn dùng sân có sẵn hoặc bỏ hình của `SanDau`, không thì hai sân chồng nhau.
- Sân mới hở nhiều lối, không có một cổng duy nhất như `SanDau`.
- Mã xuất phát cũ có 8 chỗ, map mới có 6.

### Chuông lớn, bàn thờ Vật Tế

- **Chuông lớn** đã đặt sẵn: Model `Map1.ChuongLon.ChuongLon_NgaBaTayBac`, thẻ `CoQuan_ChuongLon`, ở (-820, -770), ngã ba đường tây bắc. Quanh tâm 45 stud không có vật chặn, dốc nhẹ dưới 4 độ. Ảnh: `docs/anh-map1/64-chuong-lon.jpg`.
- **Bàn thờ**: chỗ (-13, 72) so với tâm của cả sáu sân boss đều trống, có đất phẳng, đi tới được. Không phải dời gì.
- (-13, 72) nằm **trong lòng sân** của map mới (lòng trống bán kính 140), không phải ngoài cổng như `SanDau`. Dùng sân có sẵn của map thì bàn thờ đứng giữa chỗ đánh boss: khi đó đặt mốc `CoQuan_BanTho` (một Part 6 x 5 x 4) ra mép sân, trong vòng 130 stud quanh tâm thì code nhận.

### Mặt đất và bố cục

- Đất là `Terrain`. Tia dò đất trong `Run` và `DiChuyenMap` chỉ tính `BanDo` và `SanDau`, phải thêm `workspace.Terrain`. `SuKienView` cũng chưa nhận Terrain.
- Đất không phẳng: phố cao 0, nền tháp cao 39, đáy mỏ đá -28, nóc tháp 198. `Run.outdoor` chỉ nhận chỗ lệch dưới 1,5 so với tâm map nên sẽ bỏ qua gần hết đất ngoài thành.
- `BoCuc.build` thả công trình theo bảng ô của map 2.400. Map mới đã dựng sẵn công trình, phải tắt phần này.
- Vực, suối, cầu trong `BoCucLogic` là của map cũ, `DiChuyenMap` đang dùng để kéo người rơi lên.
- Bản đồ trong game (`BanDoLogic`, `BanDoView`) vẽ theo `BoCucLogic`, phải vẽ lại theo `bo-cuc.json`.

### Cơ quan, phòng ẩn, quái

- Phần code đã có sẵn trong nhánh này. Thẻ `CoQuan_*`: tài liệu `docs/hop-dong-co-quan.md`.
- Thẻ `PhongAn_Ruong` (7), `PhongAn_TuongGia` (2), `PhongAn_Quai` (1): map chỉ có mốc, ý nghĩa ghi ở mục "Phòng ẩn" trong `tools/map1/README.md`.
- Hình lính, boss mới: README mục "Lính", "Boss".

## 5. Xuất lại khi map đổi

Lưu place `XemMap1.rbxlx` trong Studio trước, rồi:

    node tools/map1/xuat.mjs XemMap1.rbxlx tmp/tach/sach.rbxlx
    node tools/tach-quai.mjs tmp/tach/sach.rbxlx Terrain art/Map1_Dat.rbxm
    node tools/tach-quai.mjs tmp/tach/sach.rbxlx Map1 art/Map1_Canh.rbxm
    node tools/tach-quai.mjs tmp/tach/sach.rbxlx ThoiTiet art/Map1_ThoiTiet.rbxm
    node tools/tach-quai.mjs tmp/tach/sach.rbxlx XaGan art/Map1_XaGan.rbxm

Muốn có `map/Map1.rbxl` nhỏ: chạy `xuat.mjs` với đuôi ra là `.rbxl`, mở file đó bằng Studio, thêm rồi xóa một vật bất kỳ cho Studio nhận là có thay đổi, bấm Ctrl+S. Studio ghi lại dạng nhị phân, từ 279 MB còn 21,8 MB.

`.rbxl` đang nằm trong `.gitignore`, muốn đẩy phải `git add -f`.

Kiểm: dán `tools/map1/dem.luau` vào Command Bar (đổi `return` cuối thành `print`), so kết quả của hai bản.

## 6. Đã kiểm

Đếm trong Studio sau khi mở lại đúng file đã xuất:

| | Bản gốc `XemMap1` | `Map1.rbxl` mở lại | Ghép bốn file bằng Rojo |
|---|---|---|---|
| Khối gộp (Union) | 17.548 | 17.526 | 17.526 |
| Khối thường | 11.179 | 11.142 | 11.142 |
| Khối gộp mất lưới | 0 | 0 | 0 |
| Tam giác | 6.294.248 | 6.241.040 | 6.241.040 |
| Ô Terrain | 9.691.710 | 9.691.710 | 9.691.710 |
| Thẻ | 14 loại | giống hệt | giống hệt |
| Ánh sáng, Streaming | | giống hệt | giống hệt |

Phần chênh với bản gốc là hình trưng bày `TrumLai` và hai Model thừa đã bỏ. Thể tích Terrain so bằng mẫu 1/8 map: giống hệt.
`Technology` trong mẫu Rojo phải có: thiếu thì Studio tự đổi ánh sáng sang kiểu khác. Studio không cho đọc `ModelStreamingBehavior` bằng lệnh nên thiết lập này chưa so được.

Chưa kiểm: chạy với code game, điện thoại thật.

## Ba kiểu trời theo trận

Server đặt `workspace:SetAttribute("TroiKieu", tên)` lúc vào trận, bỏ trống thì trời như cũ. `ThoiTiet` ở máy người chơi tự đổi êm trong vài giây. Script không đụng `Atmosphere`, FogView vẫn giữ màu sương.

| `TroiKieu` | Trời |
|---|---|
| `giong` | Đêm Giông: mưa nặng quất xiên, gió giật, chớp dày gấp ba, trời sẫm |
| `hoang` | Hoàng Hôn Đỏ: tạnh mưa, mây rách, ánh đỏ đồng, tàn lửa bay |
| `trang` | Trăng Lạnh: tạnh mưa, xanh bạc, hơi đất là là, gần như lặng gió |

**Chưa nhìn được, chưa tính là đạt (31/12/2026, máy khóa màn hình):** ba kiểu trời này mới kiểm bằng số lúc Play (mưa, gió, mây, độ sáng đổi đúng, không lỗi). Chưa xem hình, chưa đo độ nặng, chưa thử ban đêm và điện thoại giả lập. Đừng gộp vào nhánh bản cuối của map trước khi xem.
