# Map 1: sửa xuyên vật thể (02/01/2027)

Đổi `art/Map1_Canh.rbxm` và `map/Map1.rbxl`. Hình, đất, mốc, `src/`, `tests/` giữ nguyên.

Trước đây khối chặn tàng hình là hộp thô, lệch với hình nên người lún vào tường, đá, mái hoặc đứng khựng giữa khoảng trống. Nay khối chặn đi theo từng mảnh hình.

**ĐANG DỞ, chưa vào `map1-ban-cuoi`.** Số leo, đâm, người máy dưới đây đo ngay trước khi trả 5 khối nhà ở phố chính về khối tàng hình; chưa đo lại sau bước đó.

| Mục | Kết quả trên bản này |
|---|---|
| Soi bề mặt, kể cả gờ và mái phải nhảy nhiều nhịp mới lên được | Còn 7 mảnh hở: bậc thang, má cửa nhà nguyện, khung cổng phụ, nắp hầm mộ |
| Người R15 leo 2.441 đường lên gờ, mái | Lún sâu 1.427 mảnh ở bản trước, còn 13 |
| Người R15 đâm 1.171 khuôn, 8 hướng, chạy, nhảy, lăn (41.478 lượt) | Kẹt 0, rơi 0. Ở chỗ người tới được còn 27 lần lún, thuộc 12 mảnh, phần lớn là cành, cọc, cột gãy, bậc thang tháp |
| Khối chặn tàng hình | 20.239 (hạn mức 26.000), đông nhất quanh một người 3.288 (hạn mức 3.500) ở (-300, -100) |
| `kiem-chat`, người máy | 375/375; 220/220 xuôi, 217/217 ngược |

Nhà phố, tháp gãy, tượng, đá nay tự chặn đúng theo hình. Khối rỗng ruột nằm sát mốc của game (nhà nguyện, tháp, cổng) thì chặn bằng khối tàng hình. Lý do: `DatDung.luau:62`, `Mobs.luau:87`, `VaoLai.luau:158` dò chỗ trống bằng hộp bao, nên khối rỗng mà tự chặn thì cả lòng nhà bị coi là đặc. **Thêm vật tự chặn mới thì tránh khối rỗng đứng trùm lên rương, bệ, lái buôn.**

Chưa đâm thử được 73 khuôn vì quanh đó không có chỗ lấy đà: núi viền `DatPhu`, phần trên `Thap` và `Cong`, `XacThap.Part#3x2x4`.

Cố ý để không chặn: cành cây mảnh dưới 1 stud; chóp và đỉnh tháp mà người không lên được.

Chưa đâm thử được khoảng 70 khuôn vì quanh đó không có chỗ lấy đà: núi viền `DatPhu`, phần trên `Thap` và `Cong`, `XacThap.Part#3x2x4`.

Còn biết mà chưa xử lý:

- Máy quay vẫn chui vào hình ở khoảng 3 % hướng nhìn thử, chủ yếu dưới mái cao. Phải sửa ở `MayQuay.luau`.
- `chayM1` báo một nhà nguyện không có đường vào. Dịch vụ tìm đường của Roblox với thân rộng 2 không qua được cửa 5 stud; người thật đi vào cả bảy nhà, 42/42 lượt. Code game chưa dùng dịch vụ này.

Đừng xóa hay đổi thư mục `ChanHinh`. Khối có `CollisionFidelity = PreciseConvexDecomposition` tự chặn theo hình, đừng trả về `Box`.

Dựng lại: `node tools/map1/dung.mjs <cửa sổ> va-dam-thap,va-be-mat`, chờ khoảng 100 giây rồi mới lưu.
