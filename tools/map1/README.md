# Map 1 "Thành Chuông Câm", bản mới (phong cách mẫu D)

Đã dựng: địa hình cả map 3.600, khu cổng chính, đầu phố, bốn cầu thang lên nền tháp, tháp chuông gãy (vào trong và leo lên nóc được), gian thờ, xác tháp đổ, toàn bộ phố trong thành, trọn vòng tường thành (cổng phụ tây bắc, chỗ tường vỡ phía đông, sáu thang lên mặt tường, ba nỏ lớn), sân tập và lò rèn, nghĩa địa và nhà nguyện, đủ sáu sân boss. Phần còn lại chưa dựng.

Dựng trong Roblox Studio (cần Studio mở file có tên cửa sổ là XemMap1, MCP bật):

    rojo build tools/map1/xem.project.json -o XemMap1.rbxlx
    node tools/map1/kiem-bo-cuc.mjs
    node tools/map1/dung.mjs XemMap1 troi,dat,dat2,cong,pho-cong,thap-xa,thap,bac-nen,pho,tuong,san-tap,nghia-dia,san-boss,san-nam,trum,giap,choi

Phố: `node tools/map1/xep-pho.mjs` xếp nhà, đèn, đồ vật ra `pho-cho.json` (đừng sửa tay), rồi `pho.luau` dựng theo. Kiểm sau khi dựng: `node tools/map1/dung.mjs XemMap1 kiem-pho`.
Kiểm vật lơ lửng, vật đi xuyên được, khối chặn cắn nhau: `kiem-vat` (thêm tên phần mới vào `PHAN`; cụm nến đi xuyên được là cố ý, tường gối vào tường ở đầu nối là bình thường). Xem khuôn nào nặng: `kiem-nang`.
`tuong` dựng cả khúc 6 của đoạn tường 11, `cong` chừa chỗ đó cho thang. Khuôn dùng lại nhiều nên gộp với `k=4`: bớt khoảng một phần ba tam giác.
`san-nam` dựng năm sân boss đêm 1 tới 5 bằng khuôn của `san-boss`: 1 đấu trường xích, 2 vòng tượng hiệp sĩ, 3 sân tu viện, 4 xưởng đúc chuông, 5 sân ngai vàng. Lòng sân bán kính 140 trống trên 99%; `CUC(góc, bán kính)` đặt đồ quanh tâm, `CUCD` đặt theo mặt đất thật (dùng cho đồ ngoài bán kính 152).
Trong một phần, dòng `--@chep tệp | từ | tới` chép mã của phần khác, `--@json tệp | tên` nạp bảng số.

Map tải theo khoảng cách và bỏ phần ngoài tầm 400 (`StreamOutBehavior`, đặt trong `troi`). Game thật cũng phải bật như vậy, không thì càng chạy càng nặng. `thap-xa` luôn hiện để nhìn thấy tháp từ xa.

`dat` xóa sạch Terrain trước khi dựng, nên luôn chạy trước các phần khác. Các phần `trum`, `giap`, `choi` chỉ để đi thử, không phải code của game.

Hình trang trí không va chạm. Va chạm nằm ở khối riêng trong các thư mục `Loi`, `VaCham`, `Chan`: đừng xóa.
Chế độ chơi làm chỗ kín tối hơn nhiều so với lúc dựng, nên phải xem ánh sáng khi đang chơi.

## Độ nặng đo khi chơi (sau bước 2)

Máy này giữ 60 khung/giây ở mọi góc. Trong khu mới nhìn ra: khoảng 450–540 nghìn tam giác, 390–450 lượt vẽ. Nhìn từ mép thành vào giữa: khoảng 0,9–1,1 triệu tam giác, 780–1.030 lượt vẽ, vượt mức mong muốn 720 nghìn/585. Nặng nhất là phố nhà (326 nghìn) và tháp chuông (254 nghìn), không phải khu mới.
Năm sân boss mới: 242–304 nghìn tam giác, 317–355 lượt vẽ khi đứng ở lối vào nhìn sang.
Chưa thử trên điện thoại thật. Nếu cần nhẹ hơn: ẩn `Thap` khi người chơi đứng xa trên 400 (đã có `ThapXa` thay), hoặc giảm tầm tải.
