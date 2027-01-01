# Map 4: bàn giao

Ngày 2027-01-01. **Phần hình của map đã vẽ lại hết theo kiểu mới** sếp duyệt. Chi tiết, số đo và lệnh dựng lại ở [map4-ve-chi-tiet.md](map4-ve-chi-tiet.md). Còn lại: sếp đi thử, quái, boss, cơ quan, đồ, nối code.

## Đọc gì
| Tệp | Đọc đoạn nào |
|---|---|
| [map4-khoi-tho.md](map4-khoi-tho.md) | Cả trang: số đo cổng, bài kiểm, phần chưa làm |
| [map4-mat-bang.md](map4-mat-bang.md) | "Ý chính", "Độ cao" |
| [map4-y-tuong.md](map4-y-tuong.md) | "Luật Soi Bóng", "12 khu", "Phải vẽ" |
| [mon-hut-nguoi-choi.md](mon-hut-nguoi-choi.md) | Bóng Của Mình, Trạng thái thành |
| [ke-hoach-6-map.md](ke-hoach-6-map.md) | "Vật phẩm mới" |

## Tệp trong tools/map4
| Tệp | Việc |
|---|---|
| `bo-cuc.json`, `cong.json` | Vị trí mọi thứ, vị trí và hướng 16 cổng |
| `cao.luau` | `H` độ cao, `CACH` khoảng cách, `BEN` bờ nào, `LAT` điểm soi |
| `xep-pho.mjs`, `kiem-pho.mjs`, `pho.json` | Xếp dãy phố và kiểm, chạy ngoài Studio. Đổi xong dựng lại `dat,cong,khoi` |
| `goc-pho.mjs` | Góc chụp đúng tầm mắt người chơi trong phố |
| `troi`, `dat`, `cong`, `khoi` | Dựng, chạy theo thứ tự này qua `dung.mjs` |
| `kiem-duong`, `kiem-vat` | Kiểm, chạy sau mỗi lần sửa |
| `pha` | Phá năm chỗ để thử bài kiểm. Đừng lưu |
| `chay-thu.mjs` rồi `choi-thu.mjs` | Người máy chạy mọi đường. `CHIEU=2`: chạy ngược |
| `thu-cong.mjs`, `thu-cong-that.luau` | Thử qua cổng. Phải chạy phần `thu-cong-do` trước. `HONG=1`: bỏ bước đợi |
| `may-yeu`, `may-thuong` | Bật, tắt giả lập điện thoại 4 GB và mạng 3G |
| `do-nang.mjs` | Đo tam giác và lượt vẽ |
| `va-tang.mjs` | Dò mặt tường tầng trên còn hở, thêm tấm chặn |
| `xem-cham.mjs` | Dựng lại tư thế từng lượt chạm rồi chụp gần |
| `lo-lung` | Dò mảnh treo giữa trời trong mọi khuôn |
| `sinh-quai` | Dò chỗ code sinh quái bị tính kín oan |
| `lan-chuan`, `lan-thu` | Lăn thật ở 100 chỗ ngẫu nhiên: chạy `lan-chuan` tới khi in "đủ", rồi `choi-thu.mjs` với `lan-thu.luau` |
| `diem-dat.mjs` | Đo và ghi lại bảng chỗ đặt trại, sân, rương |
| `giao` | Dọn file trước khi đưa sếp đi thử |

Ví dụ: `node tools/map4/dung.mjs XemMap4 khoi,kiem-duong`. Thêm `LUU=1` ở trước để lưu.

`XemMap4.rbxlx` và `ChoiThuMap4.rbxlx` nằm sẵn trong thư mục, không theo git. Không còn cửa sổ Studio nào của Map 4 đang mở.

## Bẫy đã gặp
- **Qua cổng:** `RequestStreamAroundAsync` gọi một lần có khi đất không tới. Dùng `AddReplicationFocus` rồi đợi dò thấy đất.
- **Vật chắn giữa đường** lọt bài dò tia nếu có lối vòng. Đã có luật "tim đường phải thông", vẫn phải chạy người máy.
- **Hốc sâu trên núi** sát viền làm người trượt vào bị kẹt.
- **Màu đất** đổi theo chất liệu cho cả map. Hai bờ dùng hai bộ chất liệu riêng, đừng dùng lẫn.
- **Nối ống `| head`** vào `dung.mjs` khi chụp làm đứt giữa chừng, ảnh cũ còn lại lẫn với ảnh mới.
- **Từ Map 3:** cơ quan không được lấn đường chính; mái và tường không được đâm xuyên giếng, hầm.

- **Ảnh phát đầu ở một góc** hay bị nền đất gồ ghề giả do Studio chưa tải nét. Chụp mỗi góc hai lần, lấy tấm sau.
- **Máy khóa màn hình:** không chụp được, độ nặng ra 0, nút tương tác không nhận bấm. Người máy và thử cổng vẫn chạy.

## Thiết kế chi tiết phải có
- Ít nhất **ba kiểu trời theo trận**, vẽ ở bước chi tiết. Bão không che tầm nhìn gần.
- **Vũ khí, đồ dùng, bùa, đồ rơi riêng** của map.
- Ánh sáng ngày ở Bờ Thật, đêm trăng ở Bờ Gương, đổi trên từng máy.
- Gộp khối để bớt lượt vẽ: khối thô đã dùng 377 trên mức 585.

## Chỗ đặt quái, boss, rương
[map4-diem-dat.md](map4-diem-dat.md) và `tools/map4/diem-dat.json`: tọa độ, độ cao, khoảng trống của 48 trại, 6 sân boss, 5 boss nhỏ, 16 cổng, phòng ẩn, lái buôn; kèm gợi ý chỗ đặt mốc trại và rương. Chưa đặt rương hay mốc nào.

Đuôi tên khuôn: `_t` là bờ Thật, `_g` là bờ Gương. Mỗi trại có ba lều (`leu1` tới `leu3`), một đống lửa ngay tâm (`lua`), ba món đồ bốc từ sáu kiểu (`dt1` tới `dt6`). `do_ban`, `do_thung`, `do_gia`, `do_xe` là đồ ngoài phố. `ruong_*` là **tường rào thấp dài 22 stud**, không phải rương.

Khối chặn mới đừng đặt tên `Chan` nếu là thứ code bật tắt. Khối to mà rỗng thì tách nhỏ, rồi chạy `sinh-quai.luau` để đo lại.

## Việc kế tiếp
1. Quái, lính, boss, cơ quan, đồ rơi, vũ khí riêng của map; soát món còn thiếu rồi khóa nội dung.
2. Nối code: vòng sương, cổng, thời tiết. Xem "Khi ghép map" ở dưới.
3. Thử điện thoại thật và nhiều người cùng qua một cổng.

## Khi ghép map
**Chỉ mang theo hai script** trong `StarterPlayerScripts`:

| Script | Việc |
|---|---|
| `NhaXa` | Chỉ vẽ kỹ khoảng 14 nhà gần nhất, nhà xa dùng bản đơn giản. Thiếu nó nhà vẫn hiện, chỉ nặng hơn. Không đụng tới máy quay |
| `ThoiTiet` | Trời và tuyết theo bờ, theo trận |

**Không mang theo** thứ chỉ để đi thử: `CongGuong`, `CongGuongMay` (cổng chạy tạm, code game làm bản thật theo nó), `MayQuayThu`, `ReplicatedStorage.Shared`, `RoiKheTam`, `ThuCongDo`, `MauNguoi`, `SanThu`.

**Bên code phải làm hai chỗ:**
1. `src/server/Mobs.luau` dòng 94, biến `flat`: thêm `workspace:FindFirstChild("Map4")`. Thiếu nó thì quái coi cả map là đất phẳng, đi xuyên tường.
2. Thêm `"Map4"` vào danh sách `M.TEN` trong `src/shared/MatDat.luau`. Danh sách nay chỉ có `Map1`, `Map2`, `Map3`; thiếu `Map4` thì `MayQuay.luau` không thấy tường nào của map này và máy quay sẽ chui tường. File đi thử đã thêm sẵn trong bản chép tạm, không sửa `src/`.

`node tools/map4/may-quay-game.mjs XemMap4` đặt đúng `MayQuay.luau` của nhánh `buoc-11` vào file để đi thử.

**Chưa thử khi ghép:** máy quay khóa mục tiêu, điện thoại thật, nhiều người qua một cổng, quái, boss, cơ quan. Danh sách đủ ở cuối mục "Đã kiểm" trong [map4-ve-chi-tiet.md](map4-ve-chi-tiet.md).
