# Map 1: sửa xuyên vật thể (02/01/2027)

Đổi `art/Map1_Canh.rbxm` và `map/Map1.rbxl`. Hình, đất, mốc, `src/`, `tests/` giữ nguyên.

Trước đây khối chặn tàng hình là hộp thô, lệch với hình nên người lún vào tường, đá, mái hoặc đứng khựng giữa khoảng trống. Nay khối chặn đi theo từng mảnh hình.

| Mục | Kết quả trên bản này |
|---|---|
| Soi bề mặt 156.360 mảnh hình | Còn 14 mảnh hở, đều là bậc thang, khung cửa, ngưỡng đã có dốc hay lối đi riêng |
| Khối chặn đứng cách hình quá 1,5 stud | 1 đến 2 chỗ |
| Người R15 đâm 1.171 khuôn, 8 hướng, chạy, nhảy, lăn (41.778 lượt) | Kẹt 0, rơi 0. 15 chỗ còn chạm nhẹ lúc đâm, 9 mảnh trong đó đã vá thêm sau lượt này |
| Khối chặn tàng hình | 20.606 (hạn mức 26.000), đông nhất quanh một người 3.497 (hạn mức 3.500) |

**Chỗ đông nhất còn sát hạn mức: 3.497 trên 3.500, ở giữa phố (200, 200). Thêm đồ ở phố thì chạy lại `node tests/map-lon.mjs`.**

Cố ý để không chặn: cành cây mảnh dưới 1 stud; mái, chóp và đỉnh tháp mà người không lên được.

Còn biết mà chưa xử lý:

- Máy quay vẫn chui vào hình ở 883 trong 28.392 hướng nhìn thử (bản trước 965), chủ yếu dưới mái cao. Phải sửa ở `MayQuay.luau`.
- `chayM1` báo một nhà nguyện không có đường vào. Dịch vụ tìm đường của Roblox với thân rộng 2 không qua được cửa 5 stud; người thật đi vào cả bảy nhà, 42/42 lượt. Code game chưa dùng dịch vụ này.

Đừng xóa hay đổi thư mục `ChanHinh`. Khối có `CollisionFidelity = PreciseConvexDecomposition` tự chặn theo hình, đừng trả về `Box`.

Dựng lại: `node tools/map1/dung.mjs <cửa sổ> va-dam-thap,va-be-mat`, chờ khoảng 100 giây rồi mới lưu.
