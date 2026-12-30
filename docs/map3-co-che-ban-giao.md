# Map 3, phần code: dừng ở đâu (31/12/2026)

Nhánh `map3-co-che`. Tạm dừng để xong Map 1 trước. Chưa gộp vào `map3-ban-cuoi`.

## Đã xong trong code
- Chạy được Map 3 (`MapSo = 3`), nước lên xuống theo 9 luật.
- 48 trại đều nối quái. Quái mới: Đỉa Bùn, Kẻ Thổi Phi Tiêu, Nấm Đi Bộ, Kẻ Giữ Cống, Người Chết Đuối, Cua Mang Mộ, Lính Chèo Thuyền. Dùng chung Xạ Thủ.
- 5 boss nhỏ: Khổng Lồ Phủ Rêu, Kẻ Cầm Đèn Tang (hình mới, đòn cũ), Mụ Lưới Chìm, Cá Nuốt Chuông, Cặp Thợ Lặn.
- 2 boss đêm: Lão Lái Đò Chìm (đêm 2), Mẹ Đầm Lầy cỡ mới (đêm 3). Số riêng cho Map 3 nằm ở `B.toRa()` và `MAT_3`, map khác giữ số cũ.
- `docs/choi-thu-map3.md`, `tools/choi-thu-map3.ps1`.

## Kết quả bài thử
Tính toán: `tools/build.ps1` không mục nào hỏng.

| Bài Studio | Đạt | Hỏng | Còn phải làm |
|---|---|---|---|
| chayMap3N | 43 | 0 | |
| chayMap3Q | 60 | 0 | |
| chayMap3E | 57 | 0 | |
| chayMap3A | 53 | 1 | Trai33: nấm chưa tới kịp. Đã nới giờ trong bài thử, chưa chạy lại |
| chayMap3B | 53 | 4 | Đo sai tầm Kẻ Giữ Cống. Đã sửa bài thử, chưa chạy lại |
| chayMap3D | 14 | 1 | Sóng Bùn: bài thử đặt boss quá sát. Đã sửa, chưa chạy lại |
| chayMap3L | 22 | 1 | Sào Móc: như trên |
| chayMap3C (`NHANH=3`) | 13 | 1 | Nước đổi đủ hai lần, sang được ngày 2. Bài thử dắt người lội đầm đầy. Đã dạy nó tránh nước, chưa chạy lại |
| chayMap3G (`NHANH=3`) | 7 | 1 | Nước xong ở giây 369, ngưỡng đặt sát quá. Đã nới, chưa chạy lại |
| chayNai | 21 | 0 | |

## Bước kế
1. Chạy lại chayMap3A, B, D, L, C. Bài C ghi thêm "đường khô giữa hai mốc kề nhau": đất khô chia hai mảng lớn, nối bằng cầu, cần xem cầu có thông lúc nước đầy không.
2. Bài chính Map 1, Map 2: chayMap2A, 2N, 2D, chaySK, chayQuaiRung, chayMap, chayCanh, chayMo, chayBossA, tranNgan. Phần chung có sửa: Mobs, MobView, MobLogic, BossView, BossLogic, Fight, Main.client.
3. Dựng lại `ChoiThuMap3.rbxl`, gộp vào `map3-ban-cuoi`.

## Chưa thử
- Nhiều người: gục dưới nước, cứu nhau, boss đi cặp.
- Điện thoại. Chưa nhìn tận mắt động tác, chỗ chớp báo đòn mới của Mẹ Đầm Lầy.
- Máu, sát thương là số tạm, chỉ cân bằng mô phỏng.

## Bỏ bớt so với bản gợi ý
Xem cuối `docs/choi-thu-map3.md`.
