# Map 5, khối thô

Ngày 2027-01-02. Mã đã viết và kiểm ngoài Studio. **Chưa dựng trong Studio**, chưa ai chạy thử, chưa đo độ nặng.

## Dựng thế nào
1. `node tools/map5/mat-bang.mjs` sinh bố cục, phải ra ĐẠT.
2. `node tools/map5/khoi.mjs` sinh danh sách khối vào `tools/map5/khoi/`.
3. `node tools/map5/kiem-khoi.mjs` và `node tools/map5/kiem-cao.mjs`, phải ra ĐẠT.
4. Mở cửa sổ `XemMap5` từ `tools/map5/xem.project.json`.
5. `node tools/map5/dung.mjs XemMap5 <phần>`, theo thứ tự: `troi`, `dat`, `khoi-khu`, `khoi-vien`, `khoi-phuong0` tới `3`, `khoi-vui0` tới `3`, `cat-vui`.

Xem trước không cần Studio: `node docs/anh-map5/ve-khoi.mjs <góc>`.

## Hình và khối chặn là một
Khối nào nhìn thấy thì chính nó chặn người, không có lớp chặn vô hình riêng. Chỉ vải, kính, vết nứt, ô cửa tối, mắt sáng và hoa văn mỏng là đi xuyên được. Tường bao quanh map là tường vô hình.

5.739 khối, 3.921 khối chặn người (gồm cả tường bao quanh map).

## Cát dâng
- Bốn phường luôn là hố thật sâu 24 stud. Nhà, tháp, tượng đứng yên.
- Mỗi phường có một lưới tấm cát dày 8 stud. Lúc lộ thì nằm khuất dưới đáy. Lúc vùi thì dâng ngang mặt cát.
- Không ghi lại đất giữa trận.
- Người mới vào phải thấy đúng, vì tấm cát do máy chủ dời. Việc này **chưa thử**.
- Ai sắp bị ép lên trần thì bài thử nhấc ra chỗ thoáng gần nhất. Mã thử: `doi-cat.luau`, chưa phải code của game.

Chỗ có vật trên đầu, cần thử kỹ vì dễ kẹt: Phường Vũ Nữ khoảng 48.800 stud vuông, Kênh Ngọc khoảng 40.300. Thợ Vàng 7.400, Lăng Mộ 6.300. Đây là số ước lượng dư, tính cả mép kè.

## Đã kiểm ngoài Studio
| Việc | Kết quả |
|---|---|
| 47 đường, phố, dốc hai chiều, cầu, bậc leo: người rộng 4 cao 6 đi lọt | Đạt |
| Bãi trại, bãi boss không vướng khối | Đạt |
| Không khối chặn nào lơ lửng | Đạt |
| Kè quanh hố kín, trừ miệng dốc | Đạt |
| Thuyền tang nằm trong lòng kênh | Đạt |
| Vật đặc ngang tầm người đều chặn | Đạt |
| Cao mặt đất bản Luau khớp bản tính, 4.000 điểm | Đạt |
| Sáu bản cố tình làm hỏng | Bắt được cả sáu |

Phố Bến Kênh không nằm trong phần dò phố, vì cầu vắt ngang qua. Cầu được dò riêng.

Máy kiểm bỏ qua rương khi dò đường. Có ít nhất hai rương sát mép đường (Đường Xương, Lối Tường Thành Cũ), người máy phải thử lại trong Studio.

## Đổi so với hình đã duyệt
- Tượng thú: thêm nanh, sừng gãy, vết nứt, mắt xanh.
- Vũ nữ đá: có mặt và vết nứt. Dáng vẫn còn thô, làm mịn ở bước làm đẹp.
- Bỏ 3 căn nhà ở Kênh Ngọc vì bịt đầu cầu. Xoay một bậc leo ở Thợ Vàng vì chắn phố.

## Chưa biết, phải có Studio
- Đổi cát có giật không, có kẹt người và quái không.
- Độ nặng. Ngưỡng 720 nghìn tam giác, 585 lượt vẽ, đích 480.
- Nhân vật thật đâm từng khuôn theo tám hướng, người máy chạy mọi đường, máy quay trên mái và trong hố.
