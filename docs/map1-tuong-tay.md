# Map 1: lối tường sập phía tây (01/01/2027)

Mở một khúc tường thành ở x -574, z từ -31 tới 0 để đi thẳng giữa Trại lính 27 (ngoài thành) và Trại lính 22 (trong thành).

| | Trước | Sau |
|---|---|---|
| Đường ngắn nhất giữa hai trại (dò trên lưới) | 1.046 stud | 483 stud |
| Người máy chạy tốc độ 28 | 42,4 giây, vòng cổng tây bắc | 17,4 giây |
| Người máy chạy tốc độ 16 | 72,9 giây | 30,4 giây |

- Lối trống rộng khoảng 30 stud, nền phẳng. Thử 26 làn cách nhau 1,5 stud, đi hai chiều: 20 làn trong lối chạy thẳng không vướng, không leo; 6 làn ngoài rìa đụng tường hoặc gạch.
- Hai khúc hai bên vỡ xiên, gạch vụn và mảng tường ngã nằm sát tường. Đá từ 2 stud trở lên có khối chặn đúng hình.
- Thang công thành chỗ đó dời xuống phía nam 65 stud. Đống đổ có cọc chéo ở (-545, -18) bỏ đi vì nằm giữa lối.
- Đi trên mặt tường tới đây thì hết lối, giống chỗ vỡ phía đông. Thang đá lên mặt tường cạnh đó vẫn dùng được.
- Thêm đường mòn `Lối Tường Sập`. Đường dừng ngay ngoài lối, vì kéo tới trại thì phải cắt gò đất cao 14 stud. Ra khỏi lối là đi bộ qua gò được.

Độ nặng, nhìn từ ngoài vào chỗ mở lúc dựng (chưa ẩn đồ xa): 181 nghìn lên 1,24 triệu tam giác, 200 lên 1.038 lần vẽ, vì giờ thấy phố bên trong. Nhìn từ trong ra không đổi: 2,74 triệu, 1.746 lần vẽ. Bộ nhớ khối va chạm 41,2 lên 41,6 MB. Chưa đo trên điện thoại thật.

**Bên code phải làm:** `src/shared/Map1Data.luau` sinh từ `tools/map1/bo-cuc.json`, giờ đã cũ nên `tests/map1-data.mjs` báo lỗi. Chạy lệnh dưới thì bản đồ trong game vẽ đúng chỗ hở và đường mòn mới:

    node tools/map1/xuat-bo-cuc.mjs

Dựng lại trên map có sẵn: `node tools/map1/dung.mjs <cửa sổ> tuong,mo-loi-tay,dat-lai`. Ảnh: `docs/anh-map1/72-tuong-sap-ngoai.jpg`, `73-tuong-sap-trong.jpg`.
