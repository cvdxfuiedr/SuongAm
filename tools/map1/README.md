# Map 1 "Thành Chuông Câm", bản mới (phong cách mẫu D)

Đã dựng: địa hình cả map 3.600, khu cổng chính, đầu phố, bốn cầu thang lên nền tháp, tháp chuông gãy (vào trong và leo lên nóc được), gian thờ, xác tháp đổ, toàn bộ phố trong thành, sân boss 6. Phần còn lại chưa dựng.

Dựng trong Roblox Studio (cần Studio mở file có tên cửa sổ là XemMap1, MCP bật):

    rojo build tools/map1/xem.project.json -o XemMap1.rbxlx
    node tools/map1/kiem-bo-cuc.mjs
    node tools/map1/dung.mjs XemMap1 troi,dat,dat2,cong,pho-cong,thap-xa,thap,bac-nen,pho,san-boss,trum,giap,choi

Phố: `node tools/map1/xep-pho.mjs` xếp nhà, đèn, đồ vật ra `pho-cho.json` (đừng sửa tay), rồi `pho.luau` dựng theo. Kiểm sau khi dựng: `node tools/map1/dung.mjs XemMap1 kiem-pho`.
Trong một phần, dòng `--@chep tệp | từ | tới` chép mã của phần khác, `--@json tệp | tên` nạp bảng số.

Map tải theo khoảng cách và bỏ phần ngoài tầm 400 (`StreamOutBehavior`, đặt trong `troi`). Game thật cũng phải bật như vậy, không thì càng chạy càng nặng. `thap-xa` luôn hiện để nhìn thấy tháp từ xa.

`dat` xóa sạch Terrain trước khi dựng, nên luôn chạy trước các phần khác. Các phần `trum`, `giap`, `choi` chỉ để đi thử, không phải code của game.

Hình trang trí không va chạm. Va chạm nằm ở khối riêng trong các thư mục `Loi`, `VaCham`, `Chan`: đừng xóa.
Chế độ chơi làm chỗ kín tối hơn nhiều so với lúc dựng, nên phải xem ánh sáng khi đang chơi.
