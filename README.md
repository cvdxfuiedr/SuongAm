# Sương Âm (tên tạm)

Game Roblox gốc: co-op chạy sương, đánh boss theo ván, bối cảnh trung cổ u tối. Thiết kế: [docs/thiet-ke.md](docs/thiet-ke.md).

**Đang ở bước 4 (nhánh `buoc-4`):** có sảnh, một trận đủ 3 đêm, phần thưởng mang về. 1-3 người, gục thì đồng đội đánh dậy. Bước 3 ở nhánh `buoc-3`, bước 2 ở `buoc-2`, bước 1 ở `master`.

Một trận (khoảng 20 phút): đứng vào vòng cổng ở sảnh → ngày 1 dọn trại, mở rương, lên cấp, sương thu về sân boss → đêm 1 Kẻ Gác Chuông → bình minh chọn thưởng → ngày 2, đêm 2 Cổ Thụ Tro → trại nghỉ (trụ chuông, lái buôn) → đêm 3 Nữ Hoàng Gương → tổng kết, nhận Xu Cổ và Mảnh Kính → về sảnh thổi, đeo, nấu mảnh ở lò kính.

## Chạy và sửa
- Dựng game: `tools/build.ps1`, rồi mở `SuongAm.rbxlx`.
- Sửa đồ họa: [docs/huong-dan-do-hoa.md](docs/huong-dan-do-hoa.md). Hình ở `art/`, không nằm trong code.
- Chữ trong game (Việt + Anh): `src/shared/Lang.luau` và `src/shared/Chu/`.
- Cách các phần nối với nhau: [docs/hop-dong-buoc-2.md](docs/hop-dong-buoc-2.md), gục và cứu: [docs/hop-dong-buoc-3.md](docs/hop-dong-buoc-3.md), sảnh + 3 đêm + phần thưởng: [docs/hop-dong-buoc-4.md](docs/hop-dong-buoc-4.md).
- Số người mỗi server chỉnh trên trang Creator Dashboard (để 3), không nằm trong file game.
- `Fight.DEV` trong `src/server/Fight.luau` bật nút DEV (trễ giả, trận mới, tới boss luôn). **Tắt trước khi mở công khai.**

| Muốn chỉnh | File trong `src/shared/` |
|---|---|
| Độ dài ngày, vòng sương, bình minh, trại nghỉ, cổng | `RunConfig.luau` |
| Đêm nào boss nào, máu nhân mấy | `NightConfig.luau` |
| Xu, mảnh kính, giá thổi và nấu | `KinhLogic.luau` |
| Người chơi: đòn, né, đỡ, tốc độ | `CombatConfig.luau` |
| Boss, máu boss theo số người | `BossConfig.luau` (Kẻ Gác Chuông), `Boss/` (hai con mới) |
| Gục và cứu | `DownLogic.luau` |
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
| `danh`, `don0`, `don150`, `lapA/B/C` | Trận boss, né và đỡ khi mạng trễ |
| `don0CT`, `don150CT`, `don0NH`, `don150NH` | Y như trên với Cổ Thụ Tro, Nữ Hoàng Gương |
| `tranA` | Sảnh: người rơm, lò kính, cổng |
| `tranB` | Đi hết trận 3 đêm và thắng |
| `tranC` | Thua giữa chừng, Reset ở từng chặng, nút DEV |
| `tranN` (chạy với `-Nguoi 2`) | 2 người thật đi cả trận, cùng nhận thưởng |
| `tranX1`, `tranX2`, `tranX3` | Chụp cảnh sảnh + trại, hai boss mới, riêng cảnh tách hình |

- **Bấm Play mà màn hình chỉ xanh mờ:** Studio đang chờ mạng, không phải lỗi game. Đóng Studio, mở lại, đợi khoảng 20 giây rồi mới bấm Play.
- **Nhiều người thật:** `tools/autotest.ps1 -Phan chayN1 -Nguoi 2 -TimeoutSec 170` (mở thêm 1 server + 2 máy khách, ngốn khoảng 6 GB RAM: tắt Studio khác, chạy từng phần một). `chayN1` gục và cứu ban ngày, `chayN2` ban đêm + có người rời, `chayN3`, `chayN4` hai máy tự chơi ban ngày, ban đêm.
- **Xem hình game mà không bật Studio lên màn hình:** `tools/autotest.ps1 -Phan xem1` (hoặc `xem2`), rồi `node tools/xem-canh.mjs xem1`. Ảnh ở `tmp/canh/`.
- **Test báo "Studio chua dang nhap Roblox":** mở Studio, đăng nhập lại rồi chạy tiếp. Đừng mở 2 Studio sát nhau: chúng giành nhau phiên đăng nhập và có thể làm văng tài khoản. `autotest.ps1` đã tự xếp hàng chuyện này.
