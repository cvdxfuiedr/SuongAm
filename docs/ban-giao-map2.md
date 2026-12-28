# Bàn giao Map 2 "Rừng Tro Tàn" 

Map 3.600 × 3.600 stud, cây khổng lồ cháy dở lệch tây bắc, ba rễ chạy khắp rừng. Hình, cách dựng lại: `docs/map2-mat-bang.md`. Bố cục tài liệu này giống `docs/ban-giao-map1.md`; chỗ nào giống Map 1 thì chỉ nhắc ngắn.

**Trạng thái:** file giao đã có trong `art/` (nhánh `do-hoa`, 28/12/2026). Chưa có `map/Map2.rbxl`. Nhánh giao: chưa chốt.

Số tạm, cần duyệt trước khi cho người chơi:

- Số lượng, vị trí, bậc của 64 rương; số trụ chuông (20) và lái buôn (8). Đang lấy theo Map 1.
- Bậc của 7 rương và 4 chỗ quái canh trong phòng ẩn.
- Số lính ở 40 trại, bậc trại, loại boss nhỏ từng bãi: **chưa chốt**, map chưa ghi gì.

## 1. Có những file gì

Các file này do lệnh ở mục 5 tạo ra.

| File | Là gì | Nặng |
|---|---|---|
| `art/Map2_Canh.rbxm` | Model `Map2`: mọi khối, phòng ẩn, thẻ, thuộc tính | 6,4 MB |
| `art/Map2_Dat.rbxm` | `Terrain`: đất, đường, nước, mây | 3,5 MB |
| `art/Map2_ThoiTiet.rbxm`, `Map2_XaGan.rbxm`, `Map2_Tieng.rbxm` | Ba LocalScript của map | dưới 10 KB |
| `map/Map2.rbxl` | Place đủ cả map, chỉ để mở ra xem | chưa có |
| `tools/map2/map2.project.json` | Mẫu Rojo, có sẵn Streaming và ánh sáng | |
| `tools/map2/moc-game.json` | 158 điểm mốc cho code đọc, đủ `x`, `cao`, `z` | |

## 2. Bỏ map vào game

Xem riêng map trước, từ thư mục gốc của repo:

    rojo build tools/map2/map2.project.json -o tmp/Map2.rbxlx

Ghép vào game giống Map 1, mục 2:

1. Chép hai mục `Terrain`, `Map2` của mẫu vào `Workspace` trong `default.project.json`, đường dẫn bỏ `../../`.
2. Bỏ mục bản đồ cũ (`BanDo`, hoặc `Terrain` và `Map1`). Hai map cùng tâm (0, 0), để cả hai thì chồng lên nhau.
3. Chép `ThoiTiet`, `XaGan`, `TiengMap` vào `StarterPlayerScripts`, thay hai script của Map 1. `ThoiTiet`, `XaGan` trùng tên với Map 1 nhưng ruột khác.
4. `ModelStreamingBehavior` là `Improved`. Chép mục `Lighting` của mẫu; `server/Main.server.luau` đang đặt lại ánh sáng nên phải sửa cả chỗ đó.
5. Sinh thư mục mốc theo mục 4. **Chưa làm thì trận không chạy.**

Đổi giữa Map 1 và Map 2 thế nào (mỗi map một place, hay nạp map lúc chơi): **chưa chốt**. Mẫu này giả định mỗi place một map.

## 3. Script và thiết lập đi kèm

| Thứ | Vì sao cần |
|---|---|
| `ThoiTiet` | Tro rơi, mù dưới rừng, gió. Thiếu thì map vẫn chạy, chỉ mất tro |
| `XaGan` | Ẩn đồ nhỏ, tắt đèn và khói ở xa; máy cảm ứng cắt gần hơn. Thiếu thì hình vẫn đúng nhưng nặng hơn |
| `TiengMap` | Tiếng gió, lửa, gỗ, quạ. Vào nhóm âm lượng `Tieng` nếu có |
| `StreamingEnabled`, tầm 192/400, `StreamOutBehavior = Opportunistic` | Thiếu thì càng chạy càng nặng |
| Khối tàng hình, gồm `Chan` và thư mục `VaCham` | Phần chặn người thật. Đừng xóa |

Bật, tắt lúc chơi bằng thuộc tính trên `workspace`:

| Thuộc tính | Giá trị |
|---|---|
| `Tro` | 0 đến 1, độ dày tro. Không đặt thì tự lên xuống từ 0,4 tới 1 |
| `TroMu` | `false`: tắt phần mù, vẫn có tro bay |
| `XaGan` | `false`: hiện hết, để so sánh |
| `XaGanNhe` | `true`: thử bản điện thoại trên máy tính, đặt trước khi vào chơi |
| `TiengMap` | `false`: tắt tiếng map |

**Sương của game:** `ThoiTiet` không đụng `Atmosphere` nữa, để riêng cho `client/FogView`. Phần mù của tro là một lớp màu tên `TroMau` nằm trong Camera, cộng hơi là là. Chưa chạy chung với `FogView` thật.

Còn một `SpawnLocation` tàng hình ở `Map2.Diem` (-280, 1580), đúng chỗ xuất phát 4, để bấm Play là đứng được. Game tự đặt chỗ sinh thì xóa nó.

## 4. Việc bên code phải làm

### Mốc

Code đọc `workspace.BanDo.Moc`. Map chưa có thư mục đó, phải sinh từ `tools/map2/moc-game.json`, cách làm y như Map 1:

- Mỗi điểm một Part tàng hình, neo, không va chạm, đặt ở `x`, `cao`, `z`.
- Tên là `loai` cộng số thứ tự trong loại đó, theo thứ tự trong file: `Trai1`, `SanBoss1`... Riêng `TamBanDo` không có số.
- `Bac`, `Kieu` chép thành thuộc tính. `ten` chỉ để đọc.
- `Trai`, `BossNho` phải tự gắn thêm `O` (mã riêng từng mốc), không thì `CanhGac` bỏ qua chúng và `Mobs` thả mọi trại cùng lúc.
- File chưa có hướng quay của mốc, giống Map 1. Mốc nào cần hướng (nhà nguyện, lái buôn, xuất phát) thì phải tự đặt.

| Loại | Số | Thuộc tính trong file | Ghi chú |
|---|---|---|---|
| `XuatPhat` | 6 | | Cổng gỗ đứng trước mặt 16 stud, về phía giữa map |
| `SanBoss` | 6 | | Phẳng, trống bán kính 140 |
| `BossNho` | 5 | | Xem bảng dưới. Map 1 có `Khu`, `Co`; Map 2 chưa có |
| `Trai` | 40 | | `Trai4` trên lưng rễ (cao 42), `Trai29` dưới khe (-45). Chưa ghi `Linh`, `Cho`, `Qua` thì code dùng mức mặc định 2 lính 1 chó |
| `Ruong` | 64 | `Bac`, `Kieu` | 40 bậc 1, 19 bậc 2 (đều `go`), 5 bậc 3 (`quy`). Map không dựng rương |
| `TruChuong` | 20 | | Map đã dựng hình trụ |
| `LaiBuon` | 8 | | Map đã dựng xe. Mốc nằm trước xe 4 stud |
| `NhaNguyen` | 7 | | Map đã dựng nhà |
| `LoRen` | 1 | | Trong Làng Lò Than, map đã dựng lò |
| `TamBanDo` | 1 | | Tâm map (0, 0), cao 0 |

- **`TamBanDo` khác `bo-cuc.json`.** Trong `bo-cuc.json` nó là cái bàn ở hốc Cổ Thụ (-380, -400), cao 41,8. `Run`, `BoCuc`, `DiChuyenMap` lại lấy mốc này làm tâm map, nên `moc-game.json` ghi (0, 0). Cái bàn có việc riêng gì trong game không: **chưa chốt**.
- Game tự dựng hình của mình ở mốc `TruChuong`, `LaiBuon`, `NhaNguyen`, `LoRen`. Map đã có hình nên sẽ có hai cái chồng nhau. Bỏ hình bên nào: **chưa chốt**.
- Trong map còn thư mục `Map2.Moc`: hình chuông, xe, đồ quanh rương, kèm mốc tàng hình tên `Ruong`, `TruChuong`, `LaiBuon` (không có số, có `Ten`). Đừng lấy nó thay cho `BanDo.Moc`, và đừng đổi tên `Map2` thành `BanDo`.

### Sân boss, xuất phát, boss nhỏ

| Số | Sân boss (x, z) | Xuất phát (x, z) |
|---|---|---|
| 1 | Sân Tro Trắng: -420, -1050 | Cửa bắc: -560, -1530 |
| 2 | Sân Lá Sắt: 560, -930 | Cửa đông bắc: 1370, -760 |
| 3 | Sân Đá Dựng: -1180, -130 | Cửa đông nam: 1370, 800 |
| 4 | Sân Rêu: 420, 240 | Cửa nam: -280, 1580 |
| 5 | Sân Thân Rỗng: 760, 960 | Cửa tây nam: -1330, 860 |
| 6 | Sân Than Nguội: -480, 1130 | Cửa tây: -1500, -480 |

| Mốc | Chỗ (x, cao, z) | Boss định đặt |
|---|---|---|
| `BossNho1` | 760, 0, 455 | Mụ Phù Thủy Tro |
| `BossNho2` | -500, -45, 620 | Sói Đầu Đàn Ba Sẹo |
| `BossNho3` | -760, 0, -30 | Lợn Than (chưa vẽ) |
| `BossNho4` | 1190, 0, 960 | Boss mượn, chưa chốt con nào |
| `BossNho5` | -1050, 0, 1010 | Boss mượn, chưa chốt con nào |

`CanhGac` đang bốc ngẫu nhiên boss nhỏ, muốn đúng con đúng chỗ thì phải sửa chỗ chọn. Sân boss đã dựng sẵn cảnh: đừng dời thêm `workspace.SanDau` vào, giống Map 1.

### Phòng ẩn

Code phòng ẩn của Map 1 đọc theo thẻ nên dùng lại được, không cần thêm vào danh sách mốc.

| Thẻ | Số | Gắn trên | Thuộc tính |
|---|---|---|---|
| `PhongAn_TuongGia` | 6 | Model `TuongGia_...`, `PrimaryPart` là khối `Chan` | không có |
| `PhongAn_Ruong` | 7 | Part 4×3×3, đáy là sàn, mặt trước -Z | `Bac`, `Kieu` |
| `PhongAn_Quai` | 4 | Part 3×6×3, đáy là sàn | `Bac` (đều là 2) |

| Phòng | Tường giả (x, z) | Rương | Quái |
|---|---|---|---|
| Bụng Rễ Nam | 130, 640 | bậc 3, `quy` | có |
| Hàm Sọ Nai | -962, -1094 | bậc 3, `quy` | có |
| Dưới hốc cây | -437, -444 | bậc 3, `quy` | không |
| Lò thứ ba | -937, 1182 | bậc 2, `quy` | có |
| Hang Khe Than | -907, 594 | bậc 2 và bậc 1, `go` | có |
| Kho dưới nhà cưa | 841, 573 | bậc 2, `quy` | không |

Bảy rương này nằm ngoài con số 64.

### Vùng tro

Không có khối hay thẻ đánh dấu vùng. Tro có ở cả map, độ mù tính theo độ cao nhân vật (`HumanoidRootPart`), chết rồi thì theo camera:

| Nhân vật ở độ cao | Người chơi thấy |
|---|---|
| dưới 16 | mù nhất |
| 16 tới 32 | bớt dần |
| trên 32 (lưng rễ cao 42, gò sọ 60) | trời quang |
| dưới -12 (khe than) | thêm đốm than bay |
| có mái ngay trên đầu | không có tro rơi, phần mù vẫn còn |

Script chỉ đổi hình trên máy người chơi. Luật "quái nhìn gần hơn khi có tro" và "quạ kéo tới khi đứng trên rễ" phải viết ở server: **chưa có, số chưa chốt**.

### Cỡ map, vòng sương, mặt đất

- Cỡ và `HALF = 1800`, `R0` trên 2.550: như Map 1. Viền núi chặn người ở khoảng 1.576 tới 1.724 tính từ tâm. Vòng sương phải tính lại, chưa chạy thử.
- `CASTLE` và các luật lâu đài không dùng cho map này.
- Đất là `Terrain`, có hai tầng đi được: sàn rừng (0 tới khoảng 18) và lưng rễ (42). Khe than -45, gò sọ 60, Tổ Quạ 90, chảng ba 121. Tia dò đất từ trên trời xuống sẽ trúng lưng rễ hoặc cầu chứ không trúng lối chui bên dưới: dò từ `cao` + 3 trở xuống.
- Quái phải biết đường đi hai tầng.
- Bản đồ trong game vẽ lại theo `tools/map2/bo-cuc.json`.
- Tắt `BoCuc.build` (thả công trình theo map cũ), giống Map 1.

Map 2 **chưa có cơ quan** (`CoQuan_*`): dây kéo sàn, rễ cắt được, thân cây lăn trong `docs/co-che-map.md` chưa dựng.

## 5. Xuất lại khi map đổi

Lưu place `XemMap2.rbxlx` trong Studio trước (không chạy cùng lúc với xuất Map 1), rồi:

    node tools/map2/xuat-moc.mjs
    node tools/map2/xuat.mjs XemMap2.rbxlx tmp/tach/sach2.rbxlx art

- `xuat.mjs` lọc bằng mã của Map 1, soi lại rồi tách các file `.rbxm`. Thiếu nhóm, còn đồ lạ, dư script hoặc sai số thẻ phòng ẩn thì nó báo và dừng, không ghi `.rbxm`.
- Mốc nào đổi trong map thì chạy `ghi-moc.mjs` (cần Studio) trước `xuat-moc.mjs`.
- Muốn có `map/Map2.rbxl` nhỏ: cho đuôi ra là `.rbxl`, mở bằng Studio, thêm rồi xóa một vật, bấm Ctrl+S. `.rbxl` nằm trong `.gitignore`, đẩy phải `git add -f`.
- So hai bản trong Studio: dán `tools/map1/dem.luau` vào Command Bar, đổi `return` cuối thành `print`.

## 6. Đã kiểm

Bản xuất tối 28/12/2026, đếm trong file đã xuất:

| | Place đã lọc | Ghép các file bằng Rojo |
|---|---|---|
| Khối gộp (Union) | 27.036 | 27.036 |
| Khối thường | 16.548 | 16.548 |
| Khối gộp mất lưới | 0 | 0 |
| Thẻ phòng ẩn | 6, 7, 4 | 6, 7, 4 |

Dữ liệu đất cũng dài bằng nhau ở hai bản. Độ cao tính trong `moc-game.json` khớp số đo trong Studio, trừ hai rương trên cao (Tổ Quạ, chảng ba).

Cần sửa hoặc duyệt trong map:

- Lái buôn 3 đứng ở đất bằng (-1371, -755). Cả tám mốc lái buôn nằm trước xe, không kẹt trong khối chặn xe.
- **Miếu Rêu**, **lò rèn**: lúc dựng bị xê 32 và 28 stud so với `bo-cuc.json`. `moc-game.json` đã ghi đúng chỗ đang đứng: (282, 700) và (718, -190). Dựng lại hai chỗ này thì đo lại, sửa bảng `SUA` trong `xuat-moc.mjs`.

Bảng trên là số của bản xuất trước. Bản hiện tại chỉ đếm trong file (27.029 khối gộp, 16.533 khối thường), chưa mở lại trong Studio.

**Bài kiểm mới (các số 348/348, 189/189 cũ bỏ, vì bài cũ quá lỏng):**

| Bài | Kết quả |
|---|---|
| `kiem`: ô 4 stud, dốc tối đa 46 độ, quét khối giữa hai ô, đếm số lượng, đứng được trên đỉnh, mốc không kẹt, tường giả và hầm kín | 1.147/1.147 mục |
| `chay-thu`: người máy đi 16 stud/giây, so cả độ cao, đường đi hai chiều và năm lối xoắn lên, xuống | 199/199 đoạn mỗi chiều |
| `chay-an`: húc, lách, nhảy khi tường còn; phá tường rồi đi vào | 6/6 phòng |

Chưa kiểm: chạy với code game, điện thoại, nhiều người chơi, đánh nhau trên lưng rễ, sương của game cùng lúc với tro.
