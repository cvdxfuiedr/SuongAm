# Sửa Map 2 sau lần quét chéo (31/12/2026)

Năm lỗi hình và khối chặn, không đụng `src/`. File đổi: `art/Map2_Canh.rbxm`, `art/Map2_Dat.rbxm`, `map/Map2.rbxl`.

| Lỗi | Trước | Sau |
|---|---|---|
| Suối, hồ sâu 2,8 stud | 90 người máy đi không nhảy: bơi 98% thời gian, kẹt 25 | sâu 1,5 stud: bơi 0%, kẹt 1 (người máy đâm thẳng vào vách rễ cao 46 stud ở 846, -441, không phải bờ suối) |
| Đá to, gốc cây to lún vào được | 90% điểm đo lún tới 3,6 stud, có chỗ hộp chặn rộng hơn hình 4,5 stud (nấm 12,5) | lún 0, rộng dư không quá 0,1 stud, đo ở độ cao 1, 2,5 và 4 stud |
| Khe Nứt Cháy không có đường lên | vách đứng 42 stud | hai dốc rộng 14 stud ở hai đầu. 11/11 người máy rơi xuống rải rác tự đi lên được trong 9 tới 21 giây, không nhảy |
| Lồng đèn cột hở khỏi tay treo | hở | thêm dây, 42 đèn |
| Tường viền đông | đứng được tới x 1714, ngưỡng của game là 1706 | 152 người máy vừa chạy vừa nhảy ra viền: xa nhất 1699,4 |

Độ nặng, đo cùng một bài trên bản cũ và bản mới:

| | Trước | Sau |
|---|---|---|
| Tổng khối | 44.209 | 37.395 |
| Khối chặn người | 19.574 | 12.770 |
| Bộ nhớ khối va chạm | 61,1 MB | 28,5 MB |
| Bộ nhớ Instances | 225,5 MB | 249,3 MB |
| Bước vật lý khi 200 người máy cùng đi | 9,8 và 11,1 ms (hai lần đo) | 9,3 ms (một lần đo) |
| 100 nghìn tia dò | 2,49 giây | 2,56 giây |

Chưa đo trên điện thoại thật.

Kiểm lại: mốc đường 1.575/1.575 và 96/96, người máy 213/213 mỗi chiều, phòng ẩn 6/6, 220 người máy thả ngẫu nhiên và 300 người máy thả sát cây, đá đều thoát ra được.

## Dựng lại

    node tools/map2/mat-bang.mjs
    node tools/map2/dung.mjs XemMap2 dat-lai,va-quet-cheo,vien

- `dat-lai`: viết lại đất ở vùng nước nông và hai dốc, nhấc đồ rừng theo mặt đất mới.
- `va-quet-cheo`: thay khối chặn của cây, đá và thêm dây đèn trên map có sẵn. Dựng lại từ đầu thì không cần, vì `ve-chung`, `rung`, `khuon-do` đã sửa.

## Còn lại

- Chưa nhìn bằng mắt vì máy khóa: bờ suối, hai dốc khe, dây đèn, ván chồng ở Lò Đôi, rễ lấn sân boss nhỏ Vòng Rễ.
- Chưa chạy các bài `chayMap2*` của game với bản này.
- Bản đồ trong game (`src/shared/BanDoRung.luau`) chưa vẽ hai dốc khe. Muốn có thì chạy lại `tools/rung-moc.mjs`.
