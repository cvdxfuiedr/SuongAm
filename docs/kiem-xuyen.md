# Kiểm xuyên vật thể

Hình của map không va chạm, khối chặn là khối tàng hình riêng. Hai thứ lệch nhau thì người lún vào hình, máy quay chui tường, hoặc bị chặn giữa khoảng không. Bài cũ (`kiem-vat`) chỉ thử một hộp nhỏ ở tâm khối dày nên bỏ sót trụ ốp, cột góc, vai đá, vật mỏng.

## Cách kiểm
1. Mở **bản chép** của place trong Studio (bài tạo khối tạm, đừng lưu).
2. `node tools/kiem-be-mat.mjs <cửa sổ> <số map>` (khoảng 8 tới 30 phút). Thêm `MANH=tmp/manh.json` ở trước để lấy dữ liệu sửa. Tham số thứ tư `x0,z0,x1,z1`: chỉ soi một vùng.
3. `node tools/gop-be-mat.mjs tmp/manh.json tools/map1/be-mat.json tools/map1/be-mat.json`: cộng dồn vào bảng sửa.
4. `node tools/map1/dung.mjs <cửa sổ> va-be-mat`: đặt khối chặn theo bảng. Quét lại, lặp tới khi hết giảm (Map 1 cần ba vòng).
5. **Chạy lại `kiem-chat` và `chay-thu`.** Khối mới có thể bít lối. Chỗ nào không được đặt khối thì ghi vào `kiem-be-mat-giu.json`.

Bài tách từng khối gộp về đúng mảnh gốc rồi bắn 16 tia quanh mọi ô người chơi đứng được, ở cao 1, 3, 5 stud:
- **Lún**: vào hình quá 1 stud mà không bị chặn.
- **Cách**: bị chặn khi hình gần nhất còn cách hơn 1,5 stud.

Đã thử bằng sáu lỗi cố tình (ván mỏng, cột mảnh, khối chặn nhỏ hơn hình, khối gộp chữ L, khối tàng hình thừa, mép thò ra): bắt đủ sáu. Năm vật đúng: bốn không báo, bậc thang có dốc tàng hình báo nhầm hai tia.

`tools/kiem-dam.luau` (chạy ở Server lúc Play, cần biến `CHO`) cho nhân vật thật chạy tốc độ 28 vào từng chỗ và thử 12 hướng máy quay.

## Không tính là lỗi
Đếm riêng trong báo cáo: vật thấp dưới 2 stud, vụn dưới 1,6 stud, que mảnh dưới 0,5 stud, vải và tấm mỏng dưới 0,2 stud, vật chỉ ngang đỉnh đầu. Tên được bỏ qua kèm lý do nằm ở `tools/kiem-be-mat-bo-qua.json`.

## Kết quả Map 1 (2027-01-01)
| | Trước | Sau |
|---|---|---|
| Vật bị lún, đi bộ gặp | 2.842 | 77 |
| Khối chặn cản quá xa hình | 1.228 | 149 |
| Nhân vật thật đâm 30 chỗ nặng: lọt vào hình | 28 | 7 (1 tới 29 khung hình) |
| Máy quay chui qua, trong 30 chỗ | 9 | 0 |
| `kiem-chat` | 375/375 | 375/375 |
| Khối trong map | 29.958 | 42.460 |

- 77 chỗ còn lại phần lớn là mép đá thấp ngang chân. 149 khối còn lại là góc hộp của nhà to, tháp canh, khán đài, tường viền map: hộp vuông quanh hình vát.
- Tìm thấy một thanh dầm gỗ chắn ngang đầu cầu thang tháp ở (13, 194, -60), trước giờ người chơi đi xuyên qua. Đã cắt ngắn trong `thap.luau`; map có sẵn thì vá bằng `va-dam-thap`.
- Cửa, tường nứt, lỗ tên trong `CoQuan` không soi, vì khối chặn do code bật tắt.
- Chưa đo trên điện thoại thật: map có thêm khoảng 12.500 khối chặn tàng hình, không thêm lượt vẽ.

## Máy quay
Mở thẳng `map/Map1.rbxl` thì không có `MayQuay` của game. Máy quay mặc định của Roblox chỉ tránh khối nhìn thấy có va chạm, nên **vẫn chui tường** dù khối chặn đúng. Muốn xem đúng thì chơi bản game đã ghép.
