# Bàn giao Map 1 "Thành Chuông Câm"

Map mới 3.600 × 3.600 stud, thay cho bản đồ 2.400 cũ. Cách dựng lại từ đầu: `tools/map1/README.md`.

**Nhánh bản cuối:** _(chưa chốt)_
**Bản xuất:** 28/12/2026, từ `XemMap1` sau commit 5741485 (có phòng ẩn, bản nhẹ cho máy cảm ứng).

## 1. Có những file gì

| File | Là gì | Nặng |
|---|---|---|
| `map/Map1.rbxl` | Place đủ cả map, mở bằng Studio là xem được | 21,8 MB |
| `art/Map1_Canh.rbxm` | Model `Map1`: mọi khối, cơ quan, phòng ẩn, thẻ, thuộc tính | 32,5 MB |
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
| `StreamingEnabled`, tầm 192/400, `StreamOutBehavior = Opportunistic` | Thiếu thì càng chạy càng nặng |
| Thư mục `Loi`, `VaCham`, `Chan`; khối `Khung` trong cơ quan | Tàng hình nhưng là phần chặn người và mốc cơ quan. Đừng xóa |

Đã bỏ khỏi bản giao vì chỉ để đi thử:

- Script `ChuThu` (mặc giáp thử) và `KhachThu` (bảng dịch chuyển, chạy nhanh).
- `GiapThu`, hình trưng bày `TrumLai` ở sân boss 6, hai Model thừa ngoài map.
- Lính và boss trong `ServerStorage`: đã có riêng trong `art/*.rbxm`.
- `CharacterAutoLoads` trả về `true` (bản đi thử tắt).

Còn lại một `SpawnLocation` tàng hình ở `Map1.DiemVao` (18, 880) để bấm Play là đứng trên đường vào thành. Game tự đặt chỗ sinh thì xóa nó.

## 4. Việc bên code phải đổi

Tọa độ mọi điểm nằm trong `tools/map1/bo-cuc.json` (`x` sang đông, `z` xuống nam, tâm map là 0, 0; `cao` so với mặt phố).

### Mốc

Code đọc `workspace.BanDo.Moc`. Map mới chưa có thư mục mốc, phải sinh ra từ mảng `diem` của `bo-cuc.json`: 6 `SanBoss`, 6 `XuatPhat`, 37 `Trai`, 6 `BossNho`, 64 `Ruong`, 8 `LaiBuon`, 20 `TruChuong`, 7 `NhaNguyen`, 1 `LoRen`, 1 `TamBanDo`.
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

### Mặt đất và bố cục

- Đất là `Terrain`. Tia dò đất trong `Run` và `DiChuyenMap` chỉ tính `BanDo` và `SanDau`, phải thêm `workspace.Terrain`. `Mobs`, `ChongHack`, `MobView` ở nhánh `co-quan` đã nhận Terrain; `SuKienView` thì chưa.
- Đất không phẳng: phố cao 0, nền tháp cao 39, đáy mỏ đá -28, nóc tháp 198. `Run.outdoor` chỉ nhận chỗ lệch dưới 1,5 so với tâm map nên sẽ bỏ qua gần hết đất ngoài thành.
- `BoCuc.build` thả công trình theo bảng ô của map 2.400. Map mới đã dựng sẵn công trình, phải tắt phần này.
- Vực, suối, cầu trong `BoCucLogic` là của map cũ, `DiChuyenMap` đang dùng để kéo người rơi lên.
- Bản đồ trong game (`BanDoLogic`, `BanDoView`) vẽ theo `BoCucLogic`, phải vẽ lại theo `bo-cuc.json`.

### Cơ quan, phòng ẩn, quái

- Thẻ `CoQuan_*`: code ở nhánh `co-quan`, tài liệu `docs/hop-dong-co-quan.md`.
- Thẻ `PhongAn_Ruong` (7), `PhongAn_TuongGia` (2), `PhongAn_Quai` (1): map chỉ có mốc, ý nghĩa ghi ở mục "Phòng ẩn" trong `tools/map1/README.md`.
- Hình lính, boss mới: README mục "Lính", "Boss". File mới phải đứng trước file cũ trong `MobView.protoOf`.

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
| Khối gộp (Union) | 17.537 | 17.515 | 17.515 |
| Khối thường | 11.142 | 11.105 | 11.105 |
| Khối gộp mất lưới | 0 | 0 | 0 |
| Tam giác | 6.284.304 | 6.231.096 | 6.231.096 |
| Ô Terrain | 9.691.710 | 9.691.710 | 9.691.710 |
| Thẻ | 13 loại | giống hệt | giống hệt |
| Ánh sáng, Streaming | | giống hệt | giống hệt |

Phần chênh với bản gốc là hình trưng bày `TrumLai` và hai Model thừa đã bỏ. Thể tích Terrain so bằng mẫu 1/8 map: giống hệt.
`Technology` trong mẫu Rojo phải có: thiếu thì Studio tự đổi ánh sáng sang kiểu khác. Studio không cho đọc `ModelStreamingBehavior` bằng lệnh nên thiết lập này chưa so được.

Chưa kiểm: chạy với code game, điện thoại thật.
