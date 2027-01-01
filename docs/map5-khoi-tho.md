# Map 5, khối thô

Ngày 2027-01-02. **Đã dựng cả map trong Studio và thử xong phần khối thô.** Chưa nối code game, chưa thử trên điện thoại.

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

## Đã thử trong Studio, 2027-01-02
Ảnh: [trước](anh-map5/khoi-tho/vu-nu-1-truoc.jpg), [giữa](anh-map5/khoi-tho/vu-nu-2-giua.jpg), [sau](anh-map5/khoi-tho/vu-nu-3-sau.jpg), [tượng vua](anh-map5/khoi-tho/tuong-vua.jpg), [toàn cảnh, đã bỏ mù để nhìn rõ](anh-map5/khoi-tho/toan-canh.jpg).

**Đổi cát** ở Phường Vũ Nữ và Kênh Ngọc, dâng rồi rút, mỗi lượt 20 giây, 54 tới 60 người máy dưới hố:
- Máy chủ và máy khách đều khoảng 60 nhịp mỗi giây, không lần nào khựng quá 50 mili giây.
- Nhân vật đứng trên cát được nâng êm, mỗi hình lệch nhiều nhất 0,13 stud.
- Không ai kẹt, kể cả người chơi đứng dưới vật che: bị nhấc ra chỗ thoáng gần nhất.
- Dâng nhanh 8 giây cũng đạt. Tắt phần nhấc người thì có 3 người máy kẹt dưới cát, nên phần này bắt buộc phải có.
- Gửi lại phường cho máy khách lúc cát đang dở và lúc đã xong: máy khách thấy đúng. Chưa thử bằng người thứ hai vào trận thật.

**Độ nặng** (28 chỗ, mỗi chỗ 4 hướng, cộng các góc đẹp): nặng nhất 138 nghìn tam giác, 394 lượt vẽ. Đích 480 lượt vẽ, nên phần làm đẹp chỉ còn khoảng 86 lượt ở góc nặng nhất. Đo trên khung 1274 x 454, chưa có quái và người chơi.

**Người máy** chạy mọi đường, phố, dốc, cầu, bậc leo, hai chiều: 320 lượt lúc lộ, 248 lượt lúc vùi, không lỗi. Dựng tường chắn thử thì báo đúng. Lượt này chưa gồm băng ngang mặt cát của phường vùi.

**Nhân vật đâm** mọi khối ở tầm người, 8 phía, cộng 150 chỗ ngẫu nhiên: 21.560 lượt lúc lộ, 13.816 lượt lúc vùi, không khối đặc nào lún. Khoảng 1/5 số lượt không có chỗ đứng để đâm; 11 khối không đâm được phía nào. Tắt chặn 12 khối nhà thử thì máy báo.
Đi xuyên được, cố ý: vải cờ, mái vải, dây giếng, hoa văn mỏng.

## Còn lại
- Mốc lớn (tượng vua, lò, tháp, vòng trăng, Thủy Các) luôn được nạp để thấy từ xa.
- Mép tấm cát vùi lộ vệt sáng ở góc ngoài kè khi nhìn từ trên cao. Sửa ở bước làm đẹp.
- Chưa thử: máy quay của game, quái đuổi, đổi cát trên điện thoại, người thứ hai vào giữa trận. Cần nối code trước.
- Đổi cát thật của game phải viết lại từ `doi-cat.luau`, chạy ở máy chủ.
