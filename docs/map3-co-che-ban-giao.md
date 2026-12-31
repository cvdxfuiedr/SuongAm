# Map 3, phần code: bàn giao (31/12/2026)

Nhánh làm việc `map3-co-che`, đã gộp vào `map3-ban-cuoi`. Bản này gồm cả Map 1 và Map 2 mới nhất (`map1-ban-cuoi` a1389ba).

## Đã xong trong code
- Chạy được Map 3 (`MapSo = 3`), nước lên xuống theo 9 luật.
- 48 trại đều nối quái. Quái mới: Đỉa Bùn, Kẻ Thổi Phi Tiêu, Nấm Đi Bộ, Kẻ Giữ Cống, Người Chết Đuối, Cua Mang Mộ, Lính Chèo Thuyền. Dùng chung Xạ Thủ.
- 5 boss nhỏ: Khổng Lồ Phủ Rêu, Kẻ Cầm Đèn Tang (hình mới, đòn cũ), Mụ Lưới Chìm, Cá Nuốt Chuông, Cặp Thợ Lặn.
- 2 boss đêm: Lão Lái Đò Chìm (đêm 2), Mẹ Đầm Lầy cỡ mới (đêm 3). Số riêng cho Map 3 nằm ở `B.toRa()` và `MAT_3`, map khác giữ số cũ.
- `docs/choi-thu-map3.md`, `dung-map3.cmd`.
- Sáu cơ quan, Thuyền Tang, mưa mù, tiếng, ba kiểu đầm.
- Trại lớn, quân thêm theo số người, Lính Khiên Tháp, Kẻ Thổi Kèn. **`TraiLon.luau` và `CanhGac.luau` dùng chung ba map: lấy `map3-ban-cuoi` thì Map 1 và Map 2 trong đó cũng đổi quân.** `map1-ban-cuoi`, `map2-ban-cuoi` chưa đổi.
- Đồ riêng: Búa Xích, Lọ Giải Độc, Vỏ Ốc Chìm (`LootLogic.RIENG`, `DoDungLogic.RIENG`, `BuaMap.luau`). Không sửa `Fight`, `Run`, `Sanh`.
- `client/DoiDat.luau`: bị dời xa mà đất chưa tải thì neo người chờ tối đa 6 giây, khỏi lọt xuống lòng đất. Phần này cũng giúp lỗi rơi khỏi map khi vào trại nghỉ (`viec-cho-ban-code-map1.md` mục 4).

## Kết quả bài thử

Studio chạy ẩn, 1 người, trên bản đã gộp. Bài có dấu * chạy trước khi kéo Map 2 mới (a1389ba) về; lần gộp đó không đổi file nào trong `src/`. Tính toán: `tools/build.ps1` không mục nào hỏng.

| Map 3 | Đạt | | Map 1, Map 2 | Đạt |
|---|---|---|---|---|
| chayMap3N mốc, nước | 43/43 | | chayM1 trọn trận Map 1 | 77/77 |
| chayMap3A trại * | 54/54 | | tranH boss đêm | 132/132 |
| chayMap3B trại * | 57/57 | | chayBossA | 37/37 |
| chayMap3E trại | 57/57 | | chayBossB | 53/53 |
| chayMap3Q từng con quái | 60/60 | | chayLinh2 | 68/68 |
| chayMap3L Lão Lái Đò | 23/23 | | chayHack | 40/40 |
| chayMap3D Mẹ Đầm Lầy | 15/15 | | chaySK | 39/39 |
| chayMap3C ngày trọn * | 14/14 | | tranNgan | 43/43 |
| chayMap3G trận ngắn * | 8/8 | | chayMap2A *, 2B | 52/52, 52/52 |
| | | | chayMap2N *, 2D * | 10/10, 7/7 |
| | | | chayQuaiRung, chayNai | 103/103, 21/21 |

Bài C, G chạy với `NHANH=3` (ngày trôi nhanh gấp ba). Không chạy lại ở đợt này: chayMap, chayMap1CQ, chayCanh, chayMo, chayMap2E.

Đã nhìn tận mắt: Trại 9 dưới đáy lúc cạn, nước dâng cuốn người lên bờ, Mẹ Đầm Lầy và chỗ chớp báo đòn ở năm đòn. Lúc nước đầy, mọi trại, sân boss, trụ chuông trên cạn đều nối nhau bằng đường khô.

Muốn tự nhìn: phần `chayMap3X`, đặt thuộc tính `Canh` của workspace (cách dùng ghi trong `AutoTest_chayMap3.luau`).

## Chưa thử
- Nhiều người: gục dưới nước, cứu nhau, boss đi cặp.
- Điện thoại thật, máy yếu.
- Nhìn tận mắt: Lão Lái Đò, các boss nhỏ, phần lớn trại dưới đáy.
- Máu, sát thương là số tạm, chỉ cân bằng mô phỏng.

## Bỏ bớt so với bản gợi ý
Xem cuối `docs/choi-thu-map3.md`.
