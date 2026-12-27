# Map 1 "Thành Chuông Câm", bản mới (phong cách mẫu D)

Đã dựng: địa hình cả map 3.600, khu cổng chính, đầu phố, bốn cầu thang lên nền tháp, sân boss 6. Tháp chuông mới là khối thô nhìn từ xa. Phần còn lại chưa dựng.

Dựng trong Roblox Studio (cần Studio mở file có tên cửa sổ là XemMap1, MCP bật):

    rojo build tools/map1/xem.project.json -o XemMap1.rbxlx
    node tools/map1/kiem-bo-cuc.mjs
    node tools/map1/dung.mjs XemMap1 troi,dat,dat2,cong,pho-cong,thap-xa,bac-nen,san-boss,trum,giap,choi

`dat` xóa sạch Terrain trước khi dựng, nên luôn chạy trước các phần khác. Các phần `trum`, `giap`, `choi` chỉ để đi thử, không phải code của game.

Hình trang trí không va chạm. Va chạm nằm ở khối riêng trong các thư mục `Loi`, `VaCham`, `Chan`: đừng xóa.
Chế độ chơi làm chỗ kín tối hơn nhiều so với lúc dựng, nên phải xem ánh sáng khi đang chơi.
