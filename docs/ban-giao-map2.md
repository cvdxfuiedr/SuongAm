# Bàn giao Map 2 "Rừng Tro Tàn" 

Map 3.600 × 3.600 stud, cây khổng lồ cháy dở lệch tây bắc, ba rễ chạy khắp rừng. Hình, cách dựng lại: `docs/map2-mat-bang.md`. Bố cục tài liệu này giống `docs/ban-giao-map1.md`; chỗ nào giống Map 1 thì chỉ nhắc ngắn.

**Trạng thái (30/12/2026):** nội dung map đã khóa, từ đây chỉ sửa lỗi. Map, quái, boss, cơ quan rừng, Gió Đổi Chiều đã chạy trong game. Còn thiếu bước nào: mục 7.

**Sửa sau quét chéo (31/12/2026):** suối lội được, khe có dốc lên, khối chặn đúng hình, xem `docs/map2-sua-quet-cheo.md`.

**Nhánh:** `map2-ban-cuoi` là bản map mới nhất. Nhánh `buoc-11` đã ghép Map 2 từ bản 0abf661, chưa có tường viền: chép thêm `art/Map2_Canh.rbxm`, `art/Map2_Dat.rbxm` mới là đủ, code không phải sửa.

Số tạm, cần duyệt trước khi cho người chơi:

- Số tạm để chơi thử: 54 rương và 10 tổ quạ treo, 16 trụ chuông, 5 lái buôn và một lái buôn đi rong.
- Bậc của 7 rương và 4 chỗ quái canh trong phòng ẩn.
- Quái ở 40 trại đã ghi loại và số (3 tới 5 con), cũng là số tạm. Bậc trại chưa ghi.

## 1. Có những file gì

Các file này do lệnh ở mục 5 tạo ra.

| File | Là gì | Nặng |
|---|---|---|
| `art/Map2_Canh.rbxm` | Model `Map2`: mọi khối, phòng ẩn, thẻ, thuộc tính | 6,4 MB |
| `art/Map2_Dat.rbxm` | `Terrain`: đất, đường, nước, mây | 3,5 MB |
| `art/Map2_ThoiTiet.rbxm`, `Map2_XaGan.rbxm`, `Map2_Tieng.rbxm` | Ba LocalScript của map | dưới 10 KB |
| `art/Map2_Quai.rbxm` | Bảy quái, bẫy sắt, rìu ném, xem `docs/map2-quai-boss.md` | 1,9 MB |
| `art/Map2_Trum.rbxm` | Sáu boss nhỏ, Chúa Nai Ba Bóng, bản bóng | 2,8 MB |
| `map/Map2.rbxl` | Place đủ cả map, chỉ để mở ra xem, dựng thẳng bằng Rojo | 10 MB |
| `tools/map2/map2.project.json` | Mẫu Rojo, có sẵn Streaming và ánh sáng | |
| `tools/map2/moc-game.json` | 143 điểm mốc cho code đọc, đủ `x`, `cao`, `z` | |

## 2. Bỏ map vào game

Xem riêng map trước, từ thư mục gốc của repo:

    rojo build tools/map2/map2.project.json -o tmp/Map2.rbxlx

Ghép vào game giống Map 1, mục 2:

1. Chép hai mục `Terrain`, `Map2` của mẫu vào `Workspace` trong `default.project.json`, đường dẫn bỏ `../../`.
2. Bỏ mục bản đồ cũ (`BanDo`, hoặc `Terrain` và `Map1`). Hai map cùng tâm (0, 0), để cả hai thì chồng lên nhau.
3. Chép `ThoiTiet`, `XaGan`, `TiengMap` vào `StarterPlayerScripts`, thay hai script của Map 1. `ThoiTiet`, `XaGan` trùng tên với Map 1 nhưng ruột khác.
4. `ModelStreamingBehavior` là `Improved`. Chép mục `Lighting` của mẫu; `server/Main.server.luau` đang đặt lại ánh sáng nên phải sửa cả chỗ đó.
5. Sinh thư mục mốc theo mục 4. `buoc-11` đã làm.

Mỗi place một map (bạn sếp chọn ở `buoc-11`): `tools/ghep-map2.mjs` đổi file project của Map 1 sang Map 2, làm hộ cả năm việc trên.

## 3. Script và thiết lập đi kèm

| Thứ | Vì sao cần |
|---|---|
| `ThoiTiet` | Thời tiết ba vùng, sự kiện Gió Đổi Chiều, tiếng mưa và gió rít. Thiếu thì map vẫn chạy, chỉ mất thời tiết |
| `XaGan` | Ẩn đồ nhỏ, tắt đèn và khói ở xa; máy cảm ứng cắt gần hơn. Thiếu thì hình vẫn đúng nhưng nặng hơn |
| `TiengMap` | Tiếng gió, lửa, gỗ, quạ. Vào nhóm âm lượng `Tieng` nếu có |
| `StreamingEnabled`, tầm 192/400, `StreamOutBehavior = Opportunistic` | Thiếu thì càng chạy càng nặng |
| Khối tàng hình, gồm `Chan`, thư mục `VaCham` và 48 tường `Vien/TuongVien` | Phần chặn người thật. Đừng xóa |

Bật, tắt lúc chơi bằng thuộc tính trên `workspace`:

| Thuộc tính | Giá trị |
|---|---|
| `Tro` | 0 đến 1, độ dày tro. Không đặt thì tự lên xuống từ 0,4 tới 1 |
| `TroMu` | `false`: tắt phần mù, vẫn có tro bay |
| `Chop` | `false`: tắt chớp khô |
| `GioDoi` | Giờ máy chủ lúc sự kiện Gió Đổi Chiều bắt đầu, xem mục 4 |
| `GioDoiTu` | Số giây nghỉ giữa hai lần tự lặp sự kiện. Chỉ để xem thử trong `XemMap2`, game thật đừng đặt |
| `XaGan` | `false`: hiện hết, để so sánh |
| `XaGanNhe` | `true`: thử bản điện thoại trên máy tính, đặt trước khi vào chơi |
| `TiengMap` | `false`: tắt tiếng map |

**Sương của game:** `ThoiTiet` không đụng `Atmosphere` nữa, để riêng cho `client/FogView`. Phần mù của tro là một lớp màu tên `TroMau` nằm trong Camera, cộng hơi là là và hai, ba vòng khói đứng quanh người lúc gió đổi. Đã chạy chung với `FogView` thật (30/12): sương xanh phủ lên tro, hai thứ không đè nhau.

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
| `BossNho` | 6 | | Xem bảng dưới. Map 1 có `Khu`, `Co`; Map 2 chưa có |
| `Trai` | 40 | `Vung`, `Quai1`, `So1`, `Quai2`, `So2` | `Quai1` là quái chính. Hai trại gần nhau nhất không cùng quái chính. `Trai4` trên lưng rễ (cao 42), `Trai29` dưới khe (-45). Code hiện chỉ đọc `Linh`, `Cho`, `Qua` nên phải thêm chỗ đọc. Tổng 160 con: Kẻ Gài Bẫy 33, Rết Rễ 26, Thợ Đốt Than 26, Nai Sọ 21, Gốc Cây Rình 19, Thợ Ném Rìu 17, Chó Tro 10, Gấu Than 8 (tám trại, mỗi trại một con) |
| `Ruong` | 54 | `Bac`, `Kieu` | Lưng rễ 6 (bậc 1), trong trại 28 (bậc 1), khu khó 16 (12 bậc 2, 4 bậc 3), trên cao 4 (2 bậc 2, 2 bậc 3). Map không dựng rương |
| `TruChuong` | 16 | | Ở chân các dốc lên rễ. Map đã dựng hình trụ |
| `LaiBuon` | 5 | | Map đã dựng xe. Mốc nằm trước xe |
| `LaiBuonRong` | 1 | | **Loại mới**: chỗ bắt đầu của lái buôn đi rong, trên lưng Rễ Nam. Đường đi: các đoạn `Lưng Rễ ...` có `tren: true` trong `bo-cuc.json`. Map không dựng xe |
| `NhaNguyen` | 7 | | Map đã dựng nhà |
| `LoRen` | 1 | | Trong Làng Lò Than, map đã dựng lò |
| `TamBanDo` | 1 | | Tâm map (0, 0), cao 0 |

- **`TamBanDo` khác `bo-cuc.json`.** Trong `bo-cuc.json` nó là cái bàn ở hốc Cổ Thụ (-380, -400), cao 41,8. `Run`, `BoCuc`, `DiChuyenMap` lại lấy mốc này làm tâm map, nên `moc-game.json` ghi (0, 0). Cái bàn có việc riêng gì trong game không: **chưa chốt**.
- Game tự dựng hình của mình ở mốc `TruChuong`, `LaiBuon`, `NhaNguyen`, `LoRen`. Map đã có hình nên sẽ có hai cái chồng nhau. `buoc-11` đã xử lý: map có sẵn hình thì game chỉ đặt chỗ bấm tàng hình.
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
| `BossNho1` | 760, 0, 455 | Mụ Phù Thủy Tro (`PhuThuyTro`, hình mới trong `Map2_Trum`) |
| `BossNho2` | -500, -45, 620 | Sói Đầu Đàn Ba Sẹo (`SoiXam`, hình mới trong `Map2_Trum`) |
| `BossNho3` | -760, 0, -30 | Lợn Than (`LonThan`) |
| `BossNho4` | 1190, 0, 960 | Thợ Săn Cụt Sừng (`ThoSanCutSung`) |
| `BossNho5` | -1050, 0, 1010 | Người Gánh Than (`NguoiGanhThan`) |
| `BossNho6` | 770, 42, -536 (lưng Rễ Đông) | Bà Mối Tổ Quạ (`BaMoiToQua`) |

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

Script chỉ đổi hình trên máy người chơi. Luật "quái nhìn gần hơn khi có tro" và "quạ kéo tới khi đứng trên rễ" đã có ở server, xem `docs/hop-dong-co-quan.md` mục 14, 15; số còn chờ chơi thử.

Hình các kiểu trời ở `docs/anh-map2/08-thoi-tiet.jpg`. Bắc: tro trắng, gió mạnh. Đông nam: hơi ẩm, giọt nhỏ từ tán cây, ít tro. Tây nam: tro sẫm, đốm than, thỉnh thoảng có lốc tro ở xa. Tán cây không tính là mái.

### Cỡ map, vòng sương, mặt đất

- Cỡ và `HALF = 1800`, `R0` trên 2.550: như Map 1. Tường tàng hình `Map2.Vien` chạy theo chân núi, cách tâm khoảng 1.590 tới 1.710. Vòng sương của `buoc-11` (mở 2.600, rồi 990, rồi 140) đã chạy trọn ngày.
- `CASTLE` và các luật lâu đài không dùng cho map này.
- Đất là `Terrain`, có hai tầng đi được: sàn rừng (0 tới khoảng 18) và lưng rễ (42). Khe than -45, gò sọ 60, Tổ Quạ 90, chảng ba 121. Tia dò đất từ trên trời xuống sẽ trúng lưng rễ hoặc cầu chứ không trúng lối chui bên dưới: dò từ `cao` + 3 trở xuống.
- Quái phải biết đường đi hai tầng.
- Bản đồ trong game vẽ lại theo `tools/map2/bo-cuc.json`.
- Tắt `BoCuc.build` (thả công trình theo map cũ), giống Map 1.

### Cơ quan của rừng

Hình ở `docs/anh-map2/07-net-rieng.jpg`, luật ở `docs/map2-net-rieng.md`. Mọi món nằm trong `Map2.NetRieng`, tìm bằng thẻ. Trừ `CoQuan_BaoDong` là Part, còn lại đều gắn trên Model. `Vung` là khối tàng hình, bằng tầm tác dụng; `Chan` là khối chặn người.

| Thẻ | Số | Code | Bộ phận, thuộc tính | Chỗ (x, z) |
|---|---|---|---|---|
| `Map2_MatThan` | 3 | mới | `Lua` (khối sáng, đèn, khói: dập thì tắt), `Loi` (cục than: đổi sang màu tro). `Re`, `GiuGiay` | (1387, 512), (-516, 1460), (-1108, -1065) |
| `Map2_NhuaSong` | 1 | mới | `Tru1` tới `Tru3`, mỗi trụ có `Den` báo từng mắt; `Vo` (bỏ đi khi đủ ba mắt), `Nhua` (đèn bên trong đang tắt) | (-361, -378) |
| `Map2_VongDayLeo` | 8 | mới | `Luoi` (bỏ đi khi đã dùng). `GiuGiay` | (865, 1127), (640, 824), (330, 860), (956, 700), (1031, 1059), (1254, 1053), (-730, 60), (-834, -24) |
| `Map2_ThanCayTreo` | 6 | mới | `Day` (chém chỗ này), `Than` (quay quanh trục X của `Truc`). `TreGiay` | (-1314, 330), (-1163, 205), (-865, 119), (-720, -72), (290, -554), (203, 1114) |
| `Map2_HoLa` | 10 | mới | Đất không bị đục, code tự làm người chậm, quái kẹt. `KetGiay`, `Trai` | (1270, 540), (106, 1251), (504, 794), (-58, 1376), (162, 971), (1158, 35), (260, 65), (458, -520), (163, -224), (202, -539) |
| `Map2_SanKeoDay` | 3 | mới | `San` đi thẳng lên `Len` stud, tay kéo `Can`, dây trong `Day`. `Cho` là tên chỗ | (949, -1043), (-1011, 1151), (-271, -478) |
| `Map2_ToQuaTreo` | 10 | mới | `To` rơi khi bắn trúng, `Day`. `Bac` | (179, -38), (514, -1344), (-749, 111), (592, 1306), (1020, 60), (-407, -744), (-438, 809), (-1153, -1088), (753, 638), (-890, 1353) |
| `CoQuan_TuongNut` | 6 | có sẵn | Rễ khô giữa dốc `LoiTat...`. `DoBen` = 2, `Re` | (47, -713), (968, -504), (66, 1138), (-80, -158), (-1174, -511), (-669, -434) |
| `CoQuan_BaoDong` | 9 | có sẵn | Quạ canh. `Tam` = 90, `Id` | (102, -649), (930, -452), (1280, 54), (-42, -17), (205, 618), (-129, 1243), (-758, -358), (-1110, -523), (-1182, -817) |
| `Map2_HinhQua` | 9 | mới | Hình quạ, nối với mốc trên bằng `Id` | cùng chỗ quạ canh |

- `CoQuan_BaoDong` hiện gọi lính canh loại `LinhCanh`. Muốn ra quạ thì giấu lính đó, dùng `Map2_HinhQua` cùng `Id`, và khi bị hạ thì bỏ hình quạ.
- Chưa chạy code cơ quan thì rễ khô không chặn người, đi xuyên qua được.

### Sự kiện Gió Đổi Chiều

Server chỉ cần một dòng: `workspace:SetAttribute("GioDoi", workspace:GetServerTimeNow())`. Mọi máy tự chạy cùng nhịp. Dừng ngang thì đặt lại `nil`.

| Giây | `TroPha` | Người chơi thấy |
|---|---|---|
| 0 tới 10 | `bao` | Gió nín, rừng rít |
| 10 tới 55 | `gio` | Dưới rừng: khói vây từ khoảng 56 stud, đốm vàng bay lên ở chỗ có đồ. Trên rễ: quang, quạ bay, tro phủ kín rừng bên dưới |
| 55 tới 95 | `mua` | Mưa đen rửa tro |
| 95 tới 185 | `quang` | Tro gần hết, rừng nhìn xa hơn. Tới giây 205 thì về như cũ |

- `TroPha` là thuộc tính trên `workspace` ở máy người chơi, để giao diện đọc.
- Đốm vàng đang chỉ 54 chỗ rương ghi sẵn, võng và tổ quạ treo. Muốn chỉ đúng rương chưa mở thì gắn thẻ `Map2_DomThan` lên rương đó, gỡ thẻ khi mở; có thẻ này thì danh sách ghi sẵn bị bỏ. Võng, tổ quạ đã dùng thì đặt `DaDung = true`.
- Dập Mắt Than thì đặt `DaDap = true` trên Model đó: tro trong vòng 900 stud mỏng đi.
- Quạ bay chỉ là hình. Quạ đánh người, quái nhìn gần hơn thì server phải làm.
- Đừng cho trùng giờ với mưa tàn lửa hay lúc đánh boss đêm.

## 5. Xuất lại khi map đổi

Lưu place `XemMap2.rbxlx` trong Studio trước (không chạy cùng lúc với xuất Map 1), rồi:

    node tools/map2/xuat-moc.mjs
    node tools/map2/xuat.mjs XemMap2.rbxlx tmp/tach/sach2.rbxlx art

- `xuat.mjs` lọc bằng mã của Map 1, soi lại rồi tách các file `.rbxm`. Thiếu nhóm, còn đồ lạ, dư script hoặc sai số thẻ phòng ẩn thì nó báo và dừng, không ghi `.rbxm`.
- Mốc nào đổi trong map thì chạy `ghi-moc.mjs` (cần Studio) trước `xuat-moc.mjs`.
- Muốn có `map/Map2.rbxl` nhỏ: cho đuôi ra là `.rbxl`, mở bằng Studio, thêm rồi xóa một vật, bấm Ctrl+S. `.rbxl` nằm trong `.gitignore`, đẩy phải `git add -f`.
- So hai bản trong Studio: dán `tools/map1/dem.luau` vào Command Bar, đổi `return` cuối thành `print`.

## 6. Đã kiểm

Độ cao tính trong `moc-game.json` khớp số đo trong Studio, trừ bốn rương trên cao.

Cần sửa hoặc duyệt trong map:

- Lái buôn 3 đứng ở đất bằng (-1371, -755). Cả năm mốc lái buôn nằm trước xe, không kẹt trong khối chặn xe.
- **Miếu Rêu**, **lò rèn**: lúc dựng bị xê 32 và 28 stud so với `bo-cuc.json`. `moc-game.json` đã ghi đúng chỗ đang đứng: (282, 700) và (718, -190). Dựng lại hai chỗ này thì đo lại, sửa bảng `SUA` trong `xuat-moc.mjs`.

Bản xuất 30/12/2026: 27.310 khối gộp, 16.898 khối thường (thêm 48 tường viền), đủ số thẻ. Đã mở bản ghép bằng Rojo trong Studio và đếm lại: khớp.

**Quét lớn 30/12/2026**

| Bài | Kết quả |
|---|---|
| `kiem-chat`: chạy cả `kiem`, thêm đi dọc mọi con đường, viền map, hố kẹt | 1.569/1.569 và 94/94 |
| `thu-kiem-chat`: cài sáu lỗi vào map để thử chính bài kiểm | bắt đủ sáu |
| `chay-thu`: người máy đi 16 stud/giây, hai chiều | 211/211 đoạn mỗi chiều |
| 40 hốc nghi kẹt: thả người máy vào cho tự nhảy ra | thoát cả 40 |
| `chay-an`: húc, lách, nhảy khi tường còn; phá tường rồi đi vào | 6/6 phòng |
| `thu-thoi-tiet` | 30/30 |
| `kiem-vat`: vật đặc ngang tầm người | 7.371 vật, 16 đi xuyên được (đá, than nhỏ, đã biết) |
| Code game `buoc-11` trên map mới, một người | 174/174 (`chayMap2A` 52, B 52, C 11, D 7, E 34, M 8, N 10) |
| Hai máy khách do máy lái, đi từ sảnh qua ba đêm tới tổng kết (đêm cho qua nhanh, không đánh hết trận) | 28/28 |
| Điện thoại yếu giả lập (Galaxy A06, đồ họa mức 1), chạy cả code game | nặng nhất 328 nghìn tam giác, 314 lượt vẽ |
| Điện thoại tầm trung giả lập (6 GB, đồ họa mức 6), chạy cả code game | nặng nhất 508 nghìn tam giác, 509 lượt vẽ |

Trần của dự án là 720 nghìn tam giác, 585 lượt vẽ. Máy giả lập chỉ đúng về độ nặng, không cho biết khung hình thật.

Lỗi tìm ra và đã sửa: leo được lên lưng núi ở đông bắc và phía tây rồi ra khỏi mép map. Nay có tường viền. Trại Xe Than dưới khe nằm trên nền than nứt đỏ, trông như đứng vào là cháy: đã đổi thành nền đất.

Hai chỗ từng ghi máy đi không tới (từ (808, -622) tới `Trai4`, và `Trai28`): không kẹt. Đường thật dài 1.363 stud, bài thử hết giờ trước khi tới.

## 7. Còn lại theo quy trình 12 bước

| Bước | Trạng thái |
|---|---|
| 1 tới 10 (ý tưởng tới quét lớn) | xong, trừ đo trên điện thoại thật |
| 5 và 9: điện thoại thật | chờ sếp cầm máy Android thử |
| 11: ba tới năm người lạ chơi thử | chờ sếp rủ người |
| 12: bản cuối | map đã gộp vào `map2-ban-cuoi`; bạn sếp lấy file map mới sang `buoc-11` |

Máu, sát thương, số rương, số quái vẫn là số tạm, chờ người thật chơi rồi chốt.

## 8. Nhắn bên code (thấy khi chơi bản ghép ngày 30/12)
Hình chơi thật: `docs/anh-map2/10-trong-game.jpg`.
- Bài `tranN` ghi cứng trùm đêm 3 của Map 1. Chạy trên Map 2 thì đổi `who[3]` thành `ChuaNaiBaBong` và bỏ đoạn `TachHinh`; em đã thử như vậy, đạt 28/28.
- Điện thoại nhỏ (705 × 338): bản đồ nhỏ đè lên nút KHÓA; dòng "SƯƠNG ĐANG RÚT MÁU! THEO MŨI TÊN" chui dưới nút KỸ NĂNG.
- Điện thoại có viền an toàn: lớp xanh khi đứng trong sương không phủ hết hai mép màn hình.
- Bản đồ lớn Map 2 chưa có tên khu (đã ghi ở `docs/viec-con-lai-buoc-11.md`). Tên, chỗ và cỡ các khu có sẵn trong `tools/map2/bo-cuc.json`, mục `khu` và `noi`.

## Ba kiểu trời theo trận

Server đặt `workspace:SetAttribute("TroiKieu", tên)` lúc vào trận, bỏ trống thì trời như cũ. `ThoiTiet` ở máy người chơi tự đổi êm trong vài giây. Script không đụng `Atmosphere`, FogView vẫn giữ màu sương.
Ba vùng trời và Gió Đổi Chiều vẫn chạy, chồng lên kiểu của trận.

| `TroiKieu` | Trời |
|---|---|
| `lua` | Rừng Âm Ỉ: tro dày, than hồng bay khắp nơi, trời nâu đỏ sẫm |
| `am` | Rừng Ẩm: mưa đen lất phất, hơi ẩm là là khắp map, trời lục xám, ít tro |
| `thoang` | Gió Lùa: gió mạnh quét tro ngang, mây rách, sáng và nhìn xa nhất |

**Chưa nhìn được, chưa tính là đạt (31/12/2026, máy khóa màn hình):** ba kiểu trời này mới kiểm bằng số lúc Play (mưa, gió, mây, độ sáng đổi đúng, không lỗi). Chưa xem hình, chưa đo độ nặng, chưa thử ban đêm và điện thoại giả lập. Đừng gộp vào nhánh bản cuối của map trước khi xem.
