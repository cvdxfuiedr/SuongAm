# Chơi thử Map 1 và Map 2 (31/12/2026)

Nhánh `map1-ban-cuoi` có đủ cả hai map. Mỗi file game chỉ chạy một map.

## Mở game

    git fetch
    git checkout map1-ban-cuoi
    git pull

| Map | Bấm đúp | Ra file | Cần có |
|---|---|---|---|
| Map 1 Thành Chuông Câm | `dung-game.cmd` | `SuongAm.rbxlx` | Rojo |
| Map 2 Rừng Tro Tàn | `dung-map2.cmd` | `ChoiThuMap2.rbxl` | Rojo và Node.js |

Studio mở lên thì bấm Play, đi vào vòng sáng trước cổng "Lên đường". Máy 16 GB nên mở từng map một.

Muốn gộp vào nhánh code thì đứng ở `buoc-11`, chạy `git merge origin/map1-ban-cuoi`, rồi đọc `docs/viec-cho-ban-code-map1.md`.

## Để ý giúp những chỗ này

1. Sân boss có đủ rộng để chạy, né, đánh không.
2. Có chỗ nào kẹt người, lơ lửng, đi xuyên hay leo ra ngoài map không.
3. Quái và boss khó quá hay dễ quá. Máu, sát thương, số rương, số quái của Map 2 vẫn là số tạm.
4. Map 2: tro có mù quá không.
5. Vào trận hay chạy nhanh có khựng không, khựng ở đâu.
6. Hai người trở lên và điện thoại thật: chưa ai thử trên bản đủ hình.

Gặp lỗi thì chụp màn hình có bản đồ lớn (phím M), ghi map nào, ngày mấy, đang làm gì.

## Đã biết, khỏi báo lại

- Ba icon bản đồ (trại, boss nhỏ, lái buôn) vẫn là ký hiệu cũ vì chưa tải ảnh lên Roblox.
- Vào trại nghỉ có thể rơi khỏi map, hiếm gặp: `toCamp` trong `src/server/Run.luau` không đợi đất tải xong.
- Map 1: lúc vào trận khựng một nhịp.
- Map 2, điện thoại nhỏ: bản đồ nhỏ đè nút KHÓA, dòng báo sương chui dưới nút KỸ NĂNG. Bản đồ lớn chưa có tên khu.
