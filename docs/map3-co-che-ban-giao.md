# Map 3, phần code: bàn giao (31/12/2026)

Nhánh làm việc `map3-co-che`. **Phần mới (cơ quan, quân thêm, trại lớn, đồ riêng) chưa vào `map3-ban-cuoi`**, chờ thử đủ. Bản này gồm cả Map 1 và Map 2 mới nhất (`map1-ban-cuoi` a1389ba).

## Đã xong trong code
- Chạy được Map 3 (`MapSo = 3`), nước lên xuống theo 9 luật.
- 48 trại đều nối quái. Quái mới: Đỉa Bùn, Kẻ Thổi Phi Tiêu, Nấm Đi Bộ, Kẻ Giữ Cống, Người Chết Đuối, Cua Mang Mộ, Lính Chèo Thuyền. Dùng chung Xạ Thủ.
- 5 boss nhỏ: Khổng Lồ Phủ Rêu, Kẻ Cầm Đèn Tang (hình mới, đòn cũ), Mụ Lưới Chìm, Cá Nuốt Chuông, Cặp Thợ Lặn.
- 2 boss đêm: Lão Lái Đò Chìm (đêm 2), Mẹ Đầm Lầy cỡ mới (đêm 3). Số riêng cho Map 3 nằm ở `B.toRa()` và `MAT_3`, map khác giữ số cũ.
- `docs/choi-thu-map3.md`, `dung-map3.cmd`.
- Sáu cơ quan, Thuyền Tang, mưa mù, tiếng, ba kiểu đầm.
- Trại lớn, quân thêm theo số người, Lính Khiên Tháp, Kẻ Thổi Kèn. **`TraiLon.luau` và `CanhGac.luau` dùng chung ba map: lấy `map3-ban-cuoi` thì Map 1 và Map 2 trong đó cũng đổi quân.** `map1-ban-cuoi`, `map2-ban-cuoi` chưa đổi.
- Đồ riêng: Búa Xích, Lọ Giải Độc, Vỏ Ốc Chìm (`LootLogic.RIENG`, `DoDungLogic.RIENG`, `BuaMap.luau`). Phần đồ không đụng `Fight`, `Run`, `Sanh`.
- `client/DoiDat.luau`: bị dời xa mà đất chưa tải thì neo người chờ tối đa 6 giây, khỏi lọt xuống lòng đất. Phần này cũng giúp lỗi rơi khỏi map khi vào trại nghỉ (`viec-cho-ban-code-map1.md` mục 4).

- Đồ riêng Map 1: Khiên Gươm, Tù Và, Huy Hiệu Lính Già. Map 2: Rìu Đôi, Pháo Tép, Răng Sói. Hình thật ở `art/VuKhiMap12.rbxm`. Khiên và rìu thứ hai cầm tay trái: `BuaMap.luau` chuyển tay sau khi `Fight` gắn xong, `Fight` không đổi. Hai bùa chưa có icon nên màn hình chỉ hiện chữ, như bùa của Map 3.
- Kiểu trời theo trận: Map 3 `workspace.DamKieu`, Map 1 và Map 2 `workspace.TroiKieu` (`shared/TroiKieu.luau`).
- Có sửa nhẹ luật chung: `CombatLogic` (đỡ, né, đâm trả), `DiChuyenLogic` (tốc độ khi giơ khiên, sau khi né sát), `Main.client` (hai dòng tốc độ, một dòng né sát). Danh sách file dùng chung đã sửa: đầu `docs/choi-thu-map3.md`.

- Sửa sau lần chơi thử 1 (máu boss, tầm trúng, bản đồ nhỏ, hòm boss, nước): `docs/map3-choi-thu-1.md`. Đã gộp đất một hồ (`map3-mot-ho` 806c81a), xem mục 6 của file đó.

## Kết quả bài thử (tối 31/12/2026, máy khóa màn hình)

Tính toán: `tools/build.ps1` không mục nào hỏng. Các bài chỉ cần server:

| Bài | Đạt |
|---|---|
| chayMap3V đồ riêng Map 3 | 16/16 |
| chayDoRieng đồ riêng, kiểu trời Map 1 và 2 | 15/15 |
| chayCam món cầm hai tay, hình đồ dùng (phần server và ô đồ) | 10/21, 11 câu còn lại đo từng khung hình nên chờ mở khóa |
| chayTrai trại lớn, hai lính mới | 24/24 |
| tranVaoLai rớt mạng vào lại | 34/34 |
| chayMap2A, 2B, 2N | 52/52, 52/52, 10/10 (2A chạy trước khi gộp đất một hồ) |
| chayHom, chayMap2O, chayMap3O hòm boss ba map, nước không giết người | 16/16, 16/16, 19/19 |
| chayMap3T tầm trúng so với hình | 2/2 |
| chayMap3N nước lên xuống, nước nông | 43/45, hai câu còn lại cần máy khách vẽ |
| chayMap3A, 3B, 3E 48 trại, boss nhỏ | 37/54, 39/57, 39/57. Câu hỏng đều là máy khách vẽ hình |
| chayMap3K kiểu đầm | 13/16, ba câu còn lại là chữ báo và độ mù trên máy khách |
| chayMap3W cơ quan | **chưa xong**: dừng ở cống 1, chỗ máy khách bấm nút. Bè, ván, Lồng Chuông, Thuyền Tang chưa thử trên đất mới |
| chayMap3Q nét riêng từng con | dừng sớm, cần máy khách vẽ |
| tranDoLuong | 18/18 |
| chayBaMon | dừng sau 8 câu đạt, ở chỗ máy khách bấm chuông lớn. Chưa rõ do khóa màn hình hay lỗi, chạy lại khi mở khóa |
| chayMap3H ba máy khách | 18/20, hai câu hỏng cần máy khách tự ra đòn |

chayMap3V, chayDoRieng, chayMap3H, chayMap3O đã thử với bản cố tình làm hỏng: đều bắt được.

Ba người ở ba trại lớn khác nhau: 25 con hoạt động, 27 con có mặt, server trung bình 16,7 ms, lâu nhất 20 ms. Trại lớn gần sân boss nhất: Map 1 cách 603 stud, Map 2 540, Map 3 287.

## Bài đang chờ mở khóa màn hình

Màn hình khóa thì Studio không vẽ, máy khách không tự đi, tự đánh, bấm nút được. **Các bài này chưa tính là đạt trên bản hiện tại.** Mở khóa rồi bấm đúp `tools\chay-cho-man-hinh.cmd` (chạy nhóm 1 rồi nhóm 2; thêm `3` là chạy nhóm 3). Kết quả gọn ở `tmp/ket-qua-cho-man-hinh.txt`.

| Nhóm | Bài, theo thứ tự |
|---|---|
| 1. Map 3 | chayCam (cầm, vung, ném các món mới, có chụp ảnh ra `tmp/chupchayCam`), N, D, L, W, C, G, Q, E, A, B, K, V, O, T, rồi H (ba máy khách, chạy một mình) |
| 2. Map 1, Map 2 | chayHack, chayBaMon, chayHom, chayMap2O, chayM1, chayCanh, chayMo, tranNgan, chayMap2C, 2D, 2E, chayMap, chayMap1CQ, tranH, chayLinh2, chayBossA, chayBossB, chayQuaiRung, chayNai, chaySK |
| 3. Giờ thật | chayMap3C không tua nhanh, khoảng 20 phút |

Lệnh này cần `tools/autotest-may-nay.tam.ps1` và `tmp/mcp.mjs`, chỉ có trên máy này.

Còn phải nhìn tận mắt: Lão Lái Đò, năm boss nhỏ, Lính Khiên Tháp, Kẻ Thổi Kèn, ba vũ khí mới trên tay và lúc vung, ba kiểu trời mỗi map (có thấy rõ quái và dấu báo đòn không), điện thoại giả lập.

## Lỗi đã biết
- Lỗi `NuocDep` khi có ba máy khách: bản `71dd2ae` đã sửa, chạy lại chayMap3H không còn thấy.
- `chayNap` thỉnh thoảng khựng.

## Chưa thử
- Nhiều người: cứu nhau, đánh boss đêm, boss đi cặp.
- Điện thoại thật, máy yếu.
- Máu, sát thương là số tạm, chỉ cân bằng mô phỏng.

## Bỏ bớt so với bản gợi ý
Xem cuối `docs/choi-thu-map3.md`.
