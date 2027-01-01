# Sương Âm (tên tạm)

Game Roblox gốc: co-op chạy sương, đánh boss theo ván, bối cảnh trung cổ u tối. Thiết kế: [docs/thiet-ke.md](docs/thiet-ke.md).

**Đang làm bước 11 (nhánh `buoc-11`): đưa Map 1, Map 2 vào game.** Mỗi bước một nhánh, nhánh sau có đủ mọi thứ của nhánh trước:

| Nhánh | Thêm gì |
|---|---|
| `master`, `buoc-2`, `buoc-3`, `buoc-4` | Đánh boss; ngày chạy sương; gục và cứu; sảnh, trận đủ 3 đêm, phần thưởng |
| `buoc-5` | 4 nhân vật, mỗi người 1 kỹ năng (phím C) và 1 chiêu cuối (phím Z), 5 boss |
| `buoc-6` | Âm thanh, chống hack dịch chuyển, chạy nhẹ |
| `buoc-7` | Hầm mộ và chìa khóa, lò rèn và đá mài, 3 sự kiện trong ngày |
| `buoc-8` | Gợi ý cho người mới, cài đặt (phím N), độ khó Sương Đặc bậc 1-5 |
| `buoc-9` | Map 2.400 stud có lâu đài 3 khu, địa điểm xáo mỗi trận, ngày 15 phút, boss ngoài map, đồ dùng (phím 1-4), chạy bứt, cột gió, dây gió, bản đồ to (phím M) |
| `buoc-10` | Giao diện và động tác tách ra `art/GiaoDien.rbxm`, `art/DongTac.rbxm` để sửa không cần code. Thêm 4 vũ khí, chất vũ khí (lửa, sét, thánh, máu, băng, độc) và điểm yếu của địch, 2 trùm: Quỷ Đá Gọi Bão, Vua Trong Sương |
| `buoc-11` | Map 1 "Thành Chuông Câm" 3.600 stud thay map cũ: đất Terrain, cơ quan, phòng ẩn, 6 sân boss, 6 chỗ xuất phát, bản đồ vẽ lại, máy quay không xuyên tường, quái và trùm mới của người vẽ. Map 2 "Rừng Tro Tàn" (bật bằng `MapSo = 2`), trận ngắn 1 ngày 1 đêm, vào lại sau rớt mạng, đo người chơi |

Một trận (khoảng 45 phút): đứng vào vòng cổng ở sảnh → ngày 1 dọn trại, mở rương, lên cấp, sương thu về sân boss → đêm 1 Kẻ Gác Chuông hoặc Cặp Chó Xích → bình minh chọn thưởng → ngày 2, đêm 2 Cổ Thụ Tro → trại nghỉ (trụ chuông, lái buôn) → đêm 3 Nữ Hoàng Gương hoặc Mẹ Đầm Lầy (chọn ở bia đá trong sảnh) → tổng kết, nhận Xu Cổ và Mảnh Kính → về sảnh thổi, đeo, nấu mảnh ở lò kính.

**Mới vào dự án: đọc [docs/co-che-game.md](docs/co-che-game.md)** (cả game trong một file: trận đấu, nhân vật, boss, quái, map, đồ, kèm tên file hình), rồi [docs/huong-dan-do-hoa.md](docs/huong-dan-do-hoa.md).

## Chạy và sửa
- Dựng và mở game: bấm đúp `dung-game.cmd` (chỉ cần Rojo). Máy viết code: `tools/build.ps1`, có chạy test trước.
- Chơi Map 2: bấm đúp `dung-map2.cmd` (cần Rojo và Node.js), hoặc `node tools/ghep-map2.mjs default.project.json choi-thu.project.json art` rồi `rojo build choi-thu.project.json -o ChoiThuMap2.rbxl`. Mỗi file game chỉ chạy một map. Trận ngắn: [docs/tran-ngan.md](docs/tran-ngan.md).
- Sửa đồ họa: [docs/huong-dan-do-hoa.md](docs/huong-dan-do-hoa.md). Hình ở `art/`, không nằm trong code. Giao diện: [docs/moc-giao-dien.md](docs/moc-giao-dien.md), động tác: [docs/moc-dong-tac.md](docs/moc-dong-tac.md).
- Chữ trong game (Việt + Anh): `src/shared/Lang.luau` và `src/shared/Chu/`.
- Cách các phần nối với nhau: [docs/hop-dong-buoc-2.md](docs/hop-dong-buoc-2.md), gục và cứu: [docs/hop-dong-buoc-3.md](docs/hop-dong-buoc-3.md), sảnh + 3 đêm + phần thưởng: [docs/hop-dong-buoc-4.md](docs/hop-dong-buoc-4.md), nhân vật + boss bước 5: [docs/hop-dong-buoc-5.md](docs/hop-dong-buoc-5.md), Map 1: [docs/hop-dong-map1.md](docs/hop-dong-map1.md), [docs/ban-giao-map1.md](docs/ban-giao-map1.md), cơ quan: [docs/hop-dong-co-quan.md](docs/hop-dong-co-quan.md). Map cũ: [docs/hop-dong-buoc-9.md](docs/hop-dong-buoc-9.md).
- Tia dò đất, dò vách: server lấy danh sách ở `Shared/MatDat`, client gọi `DatNen.ray`. Đừng liệt kê tên thư mục bằng tay. Khối nhìn thấy của Map 1 không va chạm, khối va chạm thì tàng hình.
- Số người mỗi server chỉnh trên trang Creator Dashboard (để 3), không nằm trong file game.
- Nút DEV (trễ giả, trận mới, tới boss luôn): trong Studio ai cũng thấy, ngoài Studio chỉ chủ game thấy, server kiểm từng người (`Fight.canDev`). Muốn tắt hẳn thì đặt `Fight.DEV = false` trong `src/server/Fight.luau`.
- Dữ liệu người chơi (`KinhLogic`, `Kho`): thêm trường mới thì tăng `K.VERSION`, đọc ở `K.clean` (dữ liệu cũ thiếu thì lấy mặc định), ghi ở `pack`, và thêm test vào `tests/kinh.spec.luau`. Quên `pack` là mất dữ liệu mỗi lần lưu.
- Server dời người chơi thì gọi `ChongHack.place(player, cframe)`, đừng gán CFrame từ client: client tự dời sẽ bị kéo về.

| Muốn chỉnh | File trong `src/shared/` |
|---|---|
| Độ dài ngày, vòng sương, bình minh, trại nghỉ, cổng | `RunConfig.luau` |
| Đêm nào boss nào, máu nhân mấy | `NightConfig.luau` |
| Xu, mảnh kính, giá thổi và nấu | `KinhLogic.luau` |
| Gợi ý cho người mới: lúc nào hiện, thứ tự ưu tiên, nhắc mấy lần | `HuongDanLogic.luau` (chữ ở `Chu/HuongDan.luau`, chỗ đặt ở `TouchLayout.tip`) |
| Độ khó Sương Đặc: máu, sát thương, luật từng bậc | `DoKhoLogic.luau` (chữ ở `Chu/DoKho.luau`) |
| Hầm mộ, lò rèn, đá mài | `DiaDiemLogic.luau` |
| Sự kiện trong ngày | `SuKienLogic.luau` |
| Bản đồ: nét, dấu, tên khu | `BanDoLogic.luau` (chữ ở `Chu/BanDo.luau`, màu ở `client/BanDoView.luau`) |
| Cài đặt mặc định; thưởng theo bậc Sương Đặc | `KinhLogic.luau` (`K.CAI_DAT`, `K.KHO`) |
| Người chơi: đòn, né, đỡ, tốc độ | `CombatConfig.luau` |
| 4 nhân vật: máu, kỹ năng, chiêu cuối, giờ hồi | `NhanVat.luau` (chữ ở `Chu/NhanVat.luau`) |
| Boss, máu boss theo số người | `BossConfig.luau` (Kẻ Gác Chuông), `Boss/` (sáu con còn lại) |
| Chất vũ khí, trạng thái, con nào yếu gì | `ChatLogic.luau` (chữ ở `Chu/Chat.luau`) |
| Gục và cứu | `DownLogic.luau` |
| Chống hack di chuyển (nhanh, nhảy cóc, bay, xuyên tường) | `DiChuyenLogic.luau` (server: `ChongHack.luau`) |
| Quái | `MobConfig.luau` |
| Vũ khí, đồ rơi, cấp | `Weapons.luau`, `LootLogic.luau`, `LevelLogic.luau` |

## Kiểm tra
- Không cần Studio: `D:\tools\luau\luau.exe tests\<tên>.spec.luau`, `node tests/ban-do.mjs` (map), `node tests/sanh.mjs` (sảnh, trại nghỉ). `tools/build.ps1` tự chạy mọi file `.spec.luau` cùng lúc.
- Trong Studio ẩn, câm (chạy từ terminal, tối đa 2 cửa sổ cùng lúc): `tools/chay-het.ps1 "chayA1,chayA2,chayB"` và `tools/chay-het.ps1 "chayC,chayD,danh" -ChoSec 6`. Kết quả ở `tmp/autotest<phần>.txt`.

| Phần | Kiểm gì |
|---|---|
| `chayA1`, `chayA2` | Đồ họa đủ tên; sương, gục, dậy, nút Reset |
| `chayB` | Quái, rương, cấp, túi |
| `chayC` | Giao diện điện thoại, đêm, tổng kết |
| `chayD` | Chạy bộ khắp map |
| `chayBD`, `anhM1` | Map 1: ánh sáng, bản đồ, tường sương, máy quay, nặng nhẹ ở 6 chỗ; 17 cảnh để xem, chạy xong thì `node tools/xem-canh.mjs anhM1` (ảnh ở `tmp/canh/`) |
| `chayHack` | Giả làm máy khách bị hack; chơi thường thì không bị kéo oan |
| `chayNang` | Đo tải: thời gian mỗi khung, số tin, khối tạo ra, rò bộ nhớ qua 9 trận |
| `danh`, `don0`, `don150`, `lapA/B/C` | Trận boss, né và đỡ khi mạng trễ |
| đuôi `CT`, `NH`, `CX`, `DL`, `QB`, `VS` sau `don0`, `don150` | Y như trên với Cổ Thụ Tro, Nữ Hoàng Gương, Cặp Chó Xích, Mẹ Đầm Lầy, Quỷ Đá Gọi Bão, Vua Trong Sương |
| `chayChat` | 4 vũ khí mới, chất vũ khí, trạng thái phát tác, điểm yếu trên thanh trùm và bản đồ |
| `tranH` | Bảng chọn nhân vật, kỹ năng và chiêu cuối của cả 4, nút trên điện thoại |
| `tranNB`, `tranNP` (thêm `-Nguoi 2`) | 2 người: trận với boss mới; kỹ năng giúp đồng đội |
| `tranA` | Sảnh: người rơm, lò kính, cổng |
| `tranMoi` | Người mới: gợi ý, bảng cài đặt (phím N), cất và đọc lại, rời ra vào lại không mất đồ |
| `tranAm` | Âm thanh, nhạc từng chặng, thanh âm lượng |
| `chayMo`, `chayCanh` | Hầm mộ, lò rèn, chìa khóa, đá mài; 3 kẻ canh mộ |
| `chayDoA`, `chayDoB` | Đỡ đòn kẻ săn 22 lần; như vậy mà quay lưng rồi mới bấm |
| `chaySK`, `chayTN` | 3 sự kiện trong ngày; sự kiện tự nổ đúng giờ theo seed |
| `chayN5` (thêm `-Nguoi 2`) | Sự kiện với 2 người: người bị săn gục, thoát game, chia thưởng |
| `tranKho`, `tranN8` (bài sau thêm `-Nguoi 2`) | Độ khó Sương Đặc: chọn, mở bậc, từng luật; 2 người |
| `chayUi`, `chayDong` | Giao diện lấy từ `art/GiaoDien.rbxm`; động tác lấy từ `art/DongTac.rbxm` |
| `tranB` | Đi hết trận 3 đêm và thắng |
| `tranC` | Thua giữa chừng, Reset ở từng chặng, nút DEV |
| `tranN` (chạy với `-Nguoi 2`) | 2 người thật đi cả trận, cùng nhận thưởng |
| `tranX1`, `tranX2`, `tranX3` | Chụp cảnh sảnh + trại, hai boss mới, riêng cảnh tách hình |

- **Bấm Play mà màn hình chỉ xanh mờ:** Studio đang chờ mạng, không phải lỗi game. Đóng Studio, mở lại, đợi khoảng 20 giây rồi mới bấm Play.
- **Nhiều người thật:** `tools/autotest.ps1 -Phan chayN1 -Nguoi 2 -TimeoutSec 170` (mở thêm 1 server + 2 máy khách, ngốn khoảng 6 GB RAM: tắt Studio khác, chạy từng phần một). `chayN1` gục và cứu ban ngày, `chayN2` ban đêm + có người rời, `chayN3`, `chayN4` hai máy tự chơi ban ngày, ban đêm.
- **Xem hình game mà không bật Studio lên màn hình:** `tools/autotest.ps1 -Phan xem1` (hoặc `xem2`), rồi `node tools/xem-canh.mjs xem1`. Ảnh ở `tmp/canh/`.
- **Test báo "Studio chua dang nhap Roblox":** mở Studio, đăng nhập lại rồi chạy tiếp. Đừng mở 2 Studio sát nhau: chúng giành nhau phiên đăng nhập và có thể làm văng tài khoản. `autotest.ps1` đã tự xếp hàng chuyện này.
