# Map 3 "Đầm Chuông Chìm": hình quái và boss

**Sếp đã duyệt hình ngày 30/12/2026**, kèm yêu cầu sửa `MeDamLay` và `NguoiChetDuoi`. Hai con đó đã vẽ lại, chờ sếp xem: `docs/anh-map3/07-sua-hai-con.jpg` có ảnh trước và sau. Xem đủ bộ ở `docs/anh-map3/05-quai.jpg` (8 quái) và `06-boss.jpg` (7 boss). Trong mỗi ô, con bên phải là dáng đứng, con bên trái là lúc ra đòn, hiệp sĩ đứng cạnh để so cỡ. Luật chơi ngắn của từng con ở `docs/map3-y-tuong.md`.

- `art/Map3_Quai.rbxm`: thư mục `Map3_Quai` có `XaThu`, `DiaBun`, `KeThoiPhiTieu`, `NamDiBo`, `KeGiuCong`, `NguoiChetDuoi`, `CuaMangMo`, `LinhCheoThuyen`.
- `art/Map3_Trum.rbxm`: thư mục `Map3_Trum` có `KhongLoDa`, `CanhMoDen`, `MuLuoiChim`, `CaNuotChuong`, `ThoLanNang`, `ThoLanNhe`, `LaoLaiDoChim`, `MeDamLay`, đồ rời `LuoiNem`, `OngTho`, `OngDut`.

![Tám quái](anh-map3/05-quai.jpg)
![Bảy boss](anh-map3/06-boss.jpg)

## Cách ráp (giống Map 1 và Map 2)

- Mỗi con là một `Model`. Mỗi bộ phận là một `Model` con, trong có `Khop` (khối vô hình) đặt đúng tâm xoay.
- Bàn chân ở y = 0, mặt nhìn về -Z, tay phải ở +X. Đơn vị là stud, khớp tính từ điểm giữa hai chân.
- Người: `Than, Dau, TayTrai, TayPhai, ChanTrai, ChanPhai, VuKhi`. `VuKhi` gắn vào `TayPhai`, còn lại gắn vào `Than`.
- Bốn chân: `Than, Dau, ChanTT, ChanTP, ChanST, ChanSP, Duoi`, tất cả gắn vào `Than`.
- Góc: tay chân x dương là đưa ra trước; thân và đầu x âm là cúi ra trước; `cao` nhấc cả người.
- Mọi khối đã neo, không va chạm. Góc mẫu cho từng dáng ở `tools/map3/quai-dang.luau`.

## Bên code cần thêm

**1. Tìm hình Map 3 trước.** `MobView` và `BossView` tìm theo danh sách thư mục viết sẵn. Thêm `Map3_Quai`, `Map3_Trum` vào danh sách. `XaThu`, `KhongLoDa`, `CanhMoDen` trùng tên với hình Map 1, nên khi `workspace.MapSo` là 3 phải tìm hai thư mục này **trước**; ở map khác thì đừng tìm, không thì Map 1 ra hình đầm.

**2. Khai bộ phận riêng.** `MobView` xóa mọi bộ phận không có trong bộ xương chuẩn:

| Con | Phần riêng | Gắn vào |
|---|---|---|
| `CuaMangMo` | `CangTrai`, `CangPhai`; không có `Duoi` | `Than` |
| `MuLuoiChim` | `SaoTrai`, `SaoPhai` | `Than` |
| `CaNuotChuong` | `Ham`, `Chuong` | `Dau`, `Than` |
| `LaoLaiDoChim` | `Ao`, `Sao` (thay `VuKhi`), `ConThu`, `ChiTrai`, `ChiPhai` | `Than`, `TayPhai`, `Than`, `ConThu`, `ConThu` |

**3. Dạng hai của Lão Lái Đò.** Dùng `HIEN` như các boss đang có: `Ao = {true}`, `ConThu`, `ChiTrai`, `ChiPhai` = `{false, true}`. Không khai thì cả hai dạng hiện chồng lên nhau.

**4. Mẹ Đầm Lầy** giữ đúng tên và chỗ khớp cũ, không phải khai gì thêm ngoài chỗ tìm hình.

## Tám quái

Thời gian báo trước là gợi ý, chưa đánh thử.

### Xạ Thủ (`XaThu`)
- **Hình:** lính bắn nỏ áo tơi xanh xám, sau lưng cắm bó lau và bông lách xòe như quạt.
- **Khớp:** Than (0; 2,8; 0), Dau (0; 5,15; 0), tay (±0,9; 4,95; 0), chân (±0,42; 2,8; 0), VuKhi (1,02; 2,55; -0,15). Nỏ nằm ngang, mũi về -Z.
- **Vai trò:** đánh xa. Giữ luật đang có của `XaThu`.
- **Đòn gợi ý:** giơ nỏ ngắm 0,8 giây rồi bắn một tên; bị áp sát thì lùi.

### Đỉa Bùn (`DiaBun`)
- **Hình:** đỉa ngắn mập phủ bùn, đầu là cái miệng tròn ba vòng răng.
- **Khớp:** Than (0; 0,9; 0), Dau (0; 1,75; -1,1), chân (±0,6; 0,7; -0,3 và 0,7), Duoi (0; 0,85; 0,95). "Chân" là gai bùn hai bên.
- **Vai trò:** quái nhỏ đi bầy, máu ít, trồi từ nước nông.
- **Đòn gợi ý:** lặn (`Lan`, hạ 2,6 stud), bọt sủi 0,8 giây rồi trồi lên; phóng cắn (`Phong`) báo trước 0,5 giây. Không cho cả bầy cắn cùng lúc.

### Kẻ Thổi Phi Tiêu (`KeThoiPhiTieu`)
- **Hình:** người gầy đội cái đó bắt cá chụp kín đầu, miệng đó là mặt, ống thổi dài bằng tre.
- **Khớp:** Than (0; 2,6; 0,05), Dau (0; 4,85; -0,15), tay (±0,72; 4,6; -0,1), chân (±0,36; 2,6; 0,05), VuKhi (1,05; 1,9; -0,42).
- **Vai trò:** đứng trên mái bắn độc. Leo lên tới nơi thì nó yếu.
- **Đòn gợi ý:** nâng ống (`Thoi`) 0,9 giây rồi thổi một phi tiêu. Trúng lần đầu chỉ tích độc, lần ba mới dính.

### Nấm Đi Bộ (`NamDiBo`)
- **Hình:** nấm mục đội mũ nâu rủ, thân là cuống trắng nứt, chân rễ.
- **Khớp:** Than (0; 1,7; 0), Dau (0; 4,05; 0), tay (±0,65; 3,7; 0), chân (±0,4; 1,7; 0). Không có `VuKhi`.
- **Vai trò:** chậm, chết để lại đám bào tử bán kính khoảng 6 trong 5 giây. Dụ quái khác vào được.
- **Đòn gợi ý:** vung tay (`Vung`) báo trước 0,7 giây.

### Kẻ Giữ Cống (`KeGiuCong`)
- **Hình:** người trông cống to bè, lưng đeo cánh cửa cống gỗ, tay cầm cây tay quay có bánh răng.
- **Khớp:** Than (0; 2,6; 0), Dau (0; 5,25; -0,1), tay (±0,98; 4,85; 0), chân (±0,48; 2,6; 0), VuKhi (1,52; 2,2; -0,48).
- **Vai trò:** thấy người thì chạy đi xả nước. Đánh sau lưng bị cửa cống đỡ, đánh trước mặt mới đau.
- **Đòn gợi ý:** bổ tay quay (`Van`) 0,8 giây; quay cống 3 giây, đánh trúng thì ngắt.
- **Chú ý:** xả nước chỉ nên là một vùng nước nông tạm, đừng đổi mực nước chung của map.

### Người Chết Đuối (`NguoiChetDuoi`)
- **Hình (vẽ lại 30/12/2026):** xác chết trôi da xám, mặt trần hốc mắt đen, cổ thắt thòng lọng, bụng trương tròn giữa áo rách phanh, tay buông dài, quần sẫm, tảng đá buộc sau lưng. Rong chỉ còn hai dải sau lưng.
- **Khớp:** Than (0; 2,4; 0), Dau (0; 5; -0,15), tay (±0,82; 4,6; -0,05), chân (±0,42; 2,4; 0). Không có `VuKhi`.
- **Vai trò:** nằm sấp (`Nam`) ở đáy chìm, tới gần thì dậy. Lúc nằm vẫn thấy hòn đá trên lưng để nhận ra.
- **Đòn gợi ý:** dậy mất 1,2 giây, không đánh trong lúc dậy; vồ (`Vo`) báo trước 0,6 giây.

### Cua Mang Mộ (`CuaMangMo`)
- **Hình:** cua lớn cõng cả nấm mộ, bia đá là mai, một càng to một càng nhỏ.
- **Khớp:** Than (0; 1,9; 0), Dau (0; 1,9; -1,6), chân trước (±1,3; 1,7; -0,4), chân sau (±1,3; 1,7; 0,8), CangTrai và CangPhai (±1,15; 1,9; -1,5).
- **Vai trò:** con trâu của trại. Đánh nhẹ vào bia thì nảy ra; đánh nặng hoặc đánh từ sau mới trúng thịt.
- **Đòn gợi ý:** giơ càng (`Kep`) 0,9 giây rồi kẹp; rụt vào mai (`An`, hạ 1,05 stud) đỡ đòn 2 giây.

### Lính Chèo Thuyền (`LinhCheoThuyen`)
- **Hình:** lính đội mũi thuyền úp làm mũ, giáp ván thuyền, mái chèo dài bịt đồng.
- **Khớp:** Than (0; 2,6; 0), Dau (0; 5,15; 0), tay (±0,9; 4,75; 0), chân (±0,42; 2,6; 0), VuKhi (1,43; 2,2; -0,44).
- **Vai trò:** giữ cầu và đê, đẩy người lùi.
- **Đòn gợi ý:** quét ngang (`Quet`) báo trước 0,8 giây, đẩy lùi khoảng 8 stud. Trên cầu rộng 20 stud nên giảm lực đẩy để người chơi không bị rơi oan.

## Năm boss nhỏ

### Khổng Lồ Phủ Rêu (`KhongLoDa`, vẽ lại)
- **Hình:** khối đá nhà thờ biết đi: đầu nằm dưới vòm cửa gãy, hai nắm tay là chân cột, đai thuyền chéo ngực, rong rủ. Cao khoảng 17.
- **Khớp:** Than (0; 5; 0), Dau (0; 10,4; -1,6), tay (±4; 10; 0), chân (±1,4; 5; 0).
- Giữ tên và bộ xương cũ nên dùng luật đang có. Dáng mẫu: nện (`Nen`), quét (`Quet`).

### Kẻ Cầm Đèn Tang (`CanhMoDen`, vẽ lại)
- **Hình:** người đưa tang cao gầy, khăn sô che mặt, mũ quan tài nhỏ, gậy treo ba đèn lục nhợt. Cao khoảng 11,5.
- **Khớp:** Than (0; 3,4; 0), Dau (0; 6,4; 0), tay (±1,15; 6; 0), chân (±0,5; 3,4; 0), VuKhi (1,35; 3,1; -0,1).
- Giữ tên và bộ xương cũ nên dùng luật đang có. Dáng mẫu: rọi đèn (`Roi`), quật đèn (`Quat`).

### Mụ Lưới Chìm (`MuLuoiChim`)
- **Hình:** mụ đánh cá mặt nạ trắng, sau lưng hai cần chống căng lưới như cánh, váy lưới có chì, đinh ba. Đỉnh cánh khoảng 16.
- **Khớp:** Than (0; 3,84; 0,16), Dau (0; 7,52; -0,72), tay (±1,25; 7,12; -0,56), chân (±0,58; 3,76; 0,16), VuKhi (2,24; 2,8; -1,36), SaoTrai và SaoPhai (±0,51; 6,88; 0,72).
- **Đòn gợi ý:** quăng lưới (`Quang`) 1 giây rồi ném `LuoiNem`, vùng trúng tròn đường kính 8, dính thì trói 1,5 giây, đồng đội chém lưới thì thoát ngay; đâm đinh ba 0,7 giây; kéo lưới từ xa về.
- **`LuoiNem`:** lưới xòe nằm ngang, tâm ở giữa.

### Cá Nuốt Chuông (`CaNuotChuong`)
- **Hình:** cá trê khổng lồ bốn chân, râu dài, bụng rách lộ quả chuông đồng kẹt giữa xương sườn. Dài khoảng 20.
- **Khớp:** Than (0; 4,6; 0), Dau (0; 4,8; -4,4), Ham (0; 3,9; -4,2), Chuong (0; 6,7; 0,2), chân trước (±2,2; 3,2; -3,2), chân sau (±1,7; 3,1; 3,8), Duoi (0; 4,6; 6).
- **Luật chuông:** `Chuong` treo ở khớp trên nên lắc được. Đánh trúng sườn thì chuông kêu, đủ ba lần thì nó choáng 3 giây (dáng `ChuongKeu`).
- **Đòn gợi ý:** há miệng hút (`Nuot`) 1,2 giây rồi đớp; quật đuôi 0,7 giây; giậm mình làm chuông rung một vòng quanh nó.

### Cặp Thợ Lặn (`ThoLanNang`, `ThoLanNhe`)
- **Hình:** người nặng mặc đồ lặn mũ đồng, cầm cờ lê móc lớn. Người nhẹ còng lưng cõng bễ bơm hơi, cầm móng sắt. Hai người nối nhau bằng một ống thở. Cao khoảng 10,5 và 9,5.
- **Khớp Nặng:** Than (0; 4,05; 0), Dau (0; 7,95; 0), tay (±1,53; 7,5; 0), chân (±0,83; 3,9; 0), VuKhi (2,55; 3,23; -0,93).
- **Khớp Nhẹ:** Than (0; 4,05; 0), Dau (0; 7,58; -0,07), tay (±1,05; 7,2; 0), chân (±0,57; 4,05; 0), VuKhi (1,69; 3,15; -0,69).
- **Ống thở:** hai đầu là khối vô hình `NoiOng`, một ở `Dau` người nặng, một ở `Than` người nhẹ. `OngTho` là một mắt ống dài 1 stud theo trục Z; xếp nhiều mắt thành đường võng giữa hai `NoiOng`, cách xếp mẫu ở cuối `quai-xem.luau`. Để nhẹ máy thì dùng khoảng 12 tới 16 mắt, chỉ máy người chơi tự vẽ.
- **Chặt ống:** ống có máu riêng khoảng 15%. Đứt thì xóa các mắt ống, gắn `OngDut` vào `NoiOng` hai bên, người nặng gục thở dốc (`HetHoi`) 4 giây rồi yếu hẳn, người nhẹ nhanh hơn.
- **Đòn gợi ý:** Nặng bổ cờ lê (`Bo`) 1 giây; Nhẹ đâm móng (`Dam`) 0,5 giây; hai người chạy hai bên quét ngang bằng ống, nhảy hoặc lăn qua. Không cho cả hai ra đòn cùng một nhịp.

## Boss đêm: Lão Lái Đò Chìm (`LaoLaiDoChim`)

- **Dạng một:** xác người lái đò trùm vải buồm, đồng tiền đặt trên hai mắt, sống đò và bốn đôi sườn đò cong mọc từ lưng, chống sào có móc. Vai cao khoảng 11, mũi đò khoảng 19,5.
- **Dạng hai:** ngã xuống, rồi thứ sống trong xác chui ra từ sống lưng: cổ đốt dài, mồm chẻ bốn, hai chi nhọn chống đất. Cái xác bị xách lủng lẳng bên dưới mà vẫn cầm sào. Cao khoảng 24.
- **Khớp:** Than (0; 6,04; 0,1), Ao (0; 11,21; 0,97), Dau (0; 11,31; 0), tay (±1,75; 10,72; 0,16), chân (±0,66; 5,95; 0,1), Sao (2,93; 4,78; -0,97), ConThu (0; 8,97; 1,17), ChiTrai và ChiPhai (±0,78; 11,7; 3,12).
- **Đòn dạng một:** quét sào nửa vòng (`Quet`) 0,9 giây; chọc sào thẳng 0,7 giây; móc kéo người lại.
- **Chuyển dạng:** gục 2 giây, ẩn `Ao`, hiện ba phần của con thú, đứng dậy bằng dáng `Day` trong 2,5 giây. Lúc này không gây sát thương và không nhận sát thương.
- **Đòn dạng hai:** cắm chi nhọn xuống từng bên 0,6 giây; bổ mồm xuống (`Cam`) 1,1 giây, xong cúi thấp 1,5 giây là lúc đánh; quăng cái xác quét ngang.

## Trùm cuối: Mẹ Đầm Lầy (`MeDamLay`, vẽ lại)

- **Hình (vẽ lại 30/12/2026, to hơn khoảng một phần tư tới một phần ba):** mụ mẹ gù lưng mọc lên từ gò bùn có xác thuyền, bia mộ, chuông nhỏ. Ngực hở xương sườn, mày chau, mồm toác răng dài, vai mọc cọc, vương miện sen khô xen cọc nhọn, lưng đeo bọc trứng đỉa, tay dài vuốt lớn. Đỉnh đầu cao khoảng 15,5, đỉnh sen khoảng 23.
- **Khớp, giữ y bản cũ:** Goc (0; 0; 0), Than (0; 3,4; 0,2), Dau (0; 11; -1,3), TayTrai và TayPhai (±3; 10,2; 0,1), CangTrai và CangPhai (±3,7; 5,7; 0,2). Cẳng gắn vào tay cùng bên.
- Sáu đòn đang có (`QuatTay`, `VaNguoc`, `DapBun`, `SongBun`, `PhunDoc`, `DangNuoc`) giữ nguyên tên và khớp. Chưa chạy trong game.
- Cẳng tay vẽ thẳng xuống nên lúc chưa đặt dáng nào thì vuốt chìm dưới đất 4 stud. Đứng ở dáng `Dung` là hết.

**Cỡ mới đổi tầm đòn thế nào.** Tính bằng đúng các góc trong `Poses.luau`, vuốt xa nhất cách tâm (stud):

| Đòn, lúc trúng | Hình cũ | Hình mới | `range` đang có | Gợi ý |
|---|---|---|---|---|
| `QuatTay`, `VaNguoc` | 13,7 | 17,1 | 17 | Để nguyên, giờ hình khớp với vùng trúng |
| `DapBun` | 14,6 | 17,3 | 12,5 | Tăng lên khoảng 15, không thì tay đập trúng người mà không mất máu |
| `SongBun`, `PhunDoc`, `DangNuoc` | | | | Để nguyên, vùng trúng không theo tay |

- **`RADIUS` 4,5 nên lên 6,5:** gò bùn giờ rộng khoảng 6,8 stud, rìa cọc tới khoảng 8. Để 4,5 thì người chơi đứng lún vào gò. Đổi xong xem lại `CLOSE` (7,5) và vòng an toàn `inner` 9 của `SongBun`, vì chỗ đứng sát gốc hẹp lại còn 2,5 stud.
- **`MAT` trong `ArtNames`** (chớp báo sắp đánh) giờ rơi vào trong mồm. Muốn chớp ở mắt thì đổi thành (0; 2,4; -3,2).
- Lúc gom bùn của `SongBun`, đầu vuốt cắm xuống đất khoảng 2,8 stud, hợp với động tác nên em để vậy.

## Đánh gãy bộ phận

Hình tách sẵn, luật là gợi ý, chưa có code. Cách làm như Map 2: ẩn bộ phận, thả bản sao rơi xuống, boss khựng 2 giây, rơi thêm một món.

| Boss | Bộ phận | Gãy thì |
|---|---|---|
| `MuLuoiChim` | `SaoTrai`, `SaoPhai` | Gãy một bên thì ném lưới chậm hơn, gãy cả hai thì hết ném. Dáng khựng: `GaySao` |
| `CaNuotChuong` | `Chuong` | Chuông rơi ra, nó mất đòn rung chuông |
| `CapThoLan` | ống thở | Người nặng yếu hẳn |

`CuaMangMo` có hai càng rời nên cũng gãy được nếu muốn.

## Đặt quái trong map

- Tâm mỗi trại là đống lửa: thả quái cách tâm từ 8 stud trở lên, đúng tâm thì chúng đứng lên cọc lửa.
- 48 trại đã điền `Quai1, So1, Quai2, So2` trong `tools/map3/moc-game.json`, cùng cách ghi với Map 2: `Quai1` là quái chính. Số tạm, chờ chơi thử.
- Mỗi trại 3 tới 5 con, hai loại, không trại nào toàn quái đánh xa. Hai trại gần nhau không cùng quái chính.
- `DiaBun` và `NguoiChetDuoi` chỉ ở 16 trại đáy chìm (`ngap: true`), nên chỉ gặp lúc nước rút. `XaThu`, `KeThoiPhiTieu` chỉ ở trại khô.
- `CuaMangMo` và `KeGiuCong` mỗi trại nhiều nhất một con.
- Năm trại cách cửa xuất phát dưới 330 stud chỉ có 3 con loại dễ.
- Sáu mái nhà quanh Phố Chìm hợp cho một `KeThoiPhiTieu` đứng bắn, chưa thành mốc: (270; 620), (30; 850), (545; 850), (-90; 460), (320; 80), (745; 560), đọc là (x; z). Muốn dùng thì phải thêm loại mốc mới.
- Điền lại: `node tools/map3/dien-quai.mjs`. Chỉ kiểm: thêm `--kiem`. Thử bài kiểm bằng bản làm hỏng: `--hong`.

## Cỡ vùng trúng đòn (gợi ý)

Cùng cách ghi với `radius`, `height` trong `MobConfig`. Không tính cánh lưới, sào, sen. Số ước theo hình, chưa đánh thử.

| Tên | radius | height |
|---|---|---|
| `XaThu` | 1,5 | 6,5 |
| `DiaBun` | 1,5 | 3,5 |
| `KeThoiPhiTieu` | 1,4 | 6,5 |
| `NamDiBo` | 1,9 | 7 |
| `KeGiuCong` | 1,8 | 7 |
| `NguoiChetDuoi` | 1,6 | 6,5 |
| `CuaMangMo` | 2,8 | 4,5 |
| `LinhCheoThuyen` | 1,6 | 7 |
| `KhongLoDa` | 4 | 14 |
| `CanhMoDen` | 1,8 | 9 |
| `MuLuoiChim` | 2,3 | 9,5 |
| `CaNuotChuong` | 4,2 | 9 |
| `ThoLanNang` | 2,4 | 10,5 |
| `ThoLanNhe` | 2 | 9,5 |
| `LaoLaiDoChim` dạng một | 2,5 | 14 |
| `LaoLaiDoChim` dạng hai | 4 | 18 |
| `MeDamLay` | 6,5 | 15,5 |

`CaNuotChuong` và `CuaMangMo` dài hơn bề ngang, một vòng tròn không phủ hết đầu và đuôi: nên dùng hai vòng.

## Độ nặng

| Tên | Khối | Tam giác |
|---|---|---|
| `XaThu` | 23 | 6.816 |
| `DiaBun` | 12 | 3.280 |
| `KeThoiPhiTieu` | 23 | 8.876 |
| `NamDiBo` | 16 | 4.638 |
| `KeGiuCong` | 29 | 6.378 |
| `NguoiChetDuoi` | 13 | 5.726 |
| `CuaMangMo` | 23 | 5.170 |
| `LinhCheoThuyen` | 23 | 8.532 |
| `KhongLoDa` | 39 | 6.562 |
| `CanhMoDen` | 26 | 7.076 |
| `MuLuoiChim` | 45 | 22.860 |
| `CaNuotChuong` | 27 | 10.668 |
| `ThoLanNang` | 34 | 9.176 |
| `ThoLanNhe` | 31 | 5.350 |
| `LaoLaiDoChim` | 41 | 14.626 |
| `MeDamLay` | 38 | 18.058 |
| `LuoiNem` | 3 | 2.814 |
| `OngTho` (một mắt) | 2 | 260 |
| `OngDut` | 2 | 336 |

Mức của sổ phong cách: quái dưới 50 khối, trùm không quá 50.000 tam giác.

## Đã kiểm

`tools/map3/kiem-quai.luau`: **ĐẠT** cả 19 hình (15 con, trong đó Cặp Thợ Lặn là hai hình, và ba đồ rời).
- Đủ bộ phận và `Khop`, không có khối lơ lửng, chân lệch mặt đất dưới 0,1 stud, độ nặng trong mức, mọi khối đã neo và không va chạm, khớp `MeDamLay` trùng bản cũ.
- Bài kiểm đã thử bằng 14 bản cố tình làm hỏng (mất khớp, thiếu bộ phận, chân hở đất, chân lún, khối bay, quá nặng...), bắt được cả 14.
- Đã đứng thử cả 15 con trong map thật, nước cao và nước rút: chân đúng mặt đất, không vướng đồ (trừ ba con em đặt đúng tâm trại, đứng lên cọc lửa). Không lưu gì vào map. Hai con vẽ lại chưa đặt thử lại vào map, mới kiểm trong place xem.

## Dựng lại

```
rojo build tools/map3/quai-xem.project.json -o XemQuaiMap3.rbxlx
node tools/map1/dung.mjs XemQuaiMap3 giap
node tools/map3/dung.mjs XemQuaiMap3 quai-san,quai-xa-thu,quai-dia-bun,quai-ke-thoi-phi-tieu,quai-nam-di-bo
node tools/map3/dung.mjs XemQuaiMap3 quai-ke-giu-cong,quai-nguoi-chet-duoi,quai-cua-mang-mo,quai-linh-cheo-thuyen
node tools/map3/dung.mjs XemQuaiMap3 boss-khong-lo-reu,boss-cam-den-tang,boss-mu-luoi-chim,boss-ca-nuot-chuong,boss-cap-tho-lan,boss-lao-lai-do,boss-me-dam-lay
LUU=1 node tools/map3/dung.mjs XemQuaiMap3 kiem-quai
node tools/tach-quai.mjs XemQuaiMap3.rbxlx Map3_Quai art/Map3_Quai.rbxm
node tools/tach-quai.mjs XemQuaiMap3.rbxlx Map3_Trum art/Map3_Trum.rbxm
```

Mở file place bằng Studio trước lệnh thứ hai. `quai-ten` chạy sau `quai-xem` để gắn tên trên đầu từng con và đặt chỗ vào chơi.

## Chưa thử

- Chưa con nào chạy với code game: mới ráp khớp trong place xem riêng, theo cùng công thức của game.
- Luật đánh, dạng hai, chặt ống, gãy bộ phận đều chưa có code. Số trong trang này là gợi ý.
- Chưa đo trên điện thoại thật.
- Chưa có hoạt ảnh, chỉ có góc mẫu của vài dáng.
