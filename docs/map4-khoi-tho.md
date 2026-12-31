# Map 4: khối thô

Dựng ngày 2026-12-31 theo [map4-mat-bang.md](map4-mat-bang.md). Mới là khối để thử tỉ lệ, lối đi và cổng, **chưa vẽ chi tiết**. Chờ sếp xem.

![Toàn cảnh](anh-map4/02-khoi-tho-toan-canh.jpg)

## Hai bờ khác dáng
Mỗi công trình đặt ở Bờ Thật thì chỗ soi ở Bờ Gương có đúng công trình đó.

| | Bờ Thật (nam) | Bờ Gương (bắc) |
|---|---|---|
| Dáng | thấp, nghiêng, tường cụt, không mái | cao, thẳng, mái dốc, tháp nhọn |
| Đất | gồ ghề, tuyết lẫn đất | phẳng, mượt |
| Mốc của khu | ống lò gãy, tháp ga nghiêng, vành nhà hát vỡ, đôi chân tượng lớn, đài sao cụt | lò kính cao, ga có tháp, nhà hát mái vòm, tượng lớn, đài sao mái nhọn |

Năm cặp khu, cùng góc, cùng khoảng cách, trái là Bờ Thật:

![Năm cặp](anh-map4/03-khoi-tho-nam-cap.jpg)

Bỏ màu và ánh sáng vẫn nhận ra bờ nào:

![Ảnh xám](anh-map4/04-khoi-tho-anh-xam.jpg)

Ánh sáng ngày và đêm trăng riêng từng bờ để bước vẽ chi tiết.

## Cổng Gương
![Cổng](anh-map4/05-cong-guong.jpg)

- Điểm cổng trên mặt bằng là ngã đường. Nó thành tâm **vòng trống bán kính 25** (chỗ cho món Bóng Của Mình). Khung cổng lùi ra sau 29 stud để không chắn đường.
- Cạnh mỗi cổng có một bệ phẳng để đặt rương (món Trạng thái thành), nhãn `Map4_ChoRuong`.
- Hướng và vị trí 16 cổng nằm trong `tools/map4/cong.json`, tính bằng `cho-cong.mjs`.

**Cho bên code game.** `RequestStreamAroundAsync` gọi một lần không đủ: 5 trên 8 lần thử, đất ở đầu bên kia không tới dù lệnh đã trả về. Cách dùng ở đây là `Player:AddReplicationFocus(ChoRa)`, hỏi máy người chơi đã dò thấy đất chưa, có rồi mới `PivotTo`, 3 giây sau thì `RemoveReplicationFocus`. Mã mẫu trong `tools/map4/cong.luau`.

| Thử qua cổng | Lượt | Rơi xuyên đất | Quá giờ | Đợi lâu nhất |
|---|---|---|---|---|
| Máy thường | 16 | 0 | 0 | 0,07 giây |
| Giả lập điện thoại 4 GB, mạng 3G | 16 | 0 | 0 | 1,32 giây |
| Bản cố tình bỏ bước đợi, máy yếu | 16 | 16 | 0 | |
| Bấm giữ nút rồi bước qua gương | 8 | 0 | 0 | |

## Đã kiểm
| Bài | Kết quả |
|---|---|
| Đường, điểm, sân boss, vòng trống, hố kẹt (`kiem-duong`) | 1963 / 1963 |
| Người máy chạy mọi đường, cầu, dốc, hai chiều | 529 đoạn mỗi chiều, không kẹt |
| Năm chỗ cố tình phá (`pha`) | bị bắt đủ |
| Vật nhìn đặc mà đi xuyên được | 0 |
| Nặng nhất trong 8 góc, máy thường | 121 nghìn tam giác, 377 lượt vẽ |
| Nặng nhất trong 8 góc, giả lập 4 GB | 35 nghìn tam giác, 135 lượt vẽ |

Lần đầu người máy kẹt ở nhiều cổng vì cổng dựng giữa ngã đường, bài dò tia không thấy. Đã dời cổng và thêm luật "tim đường phải thông".

## Chưa làm, chưa kiểm
- Độ nặng đo trước khi thêm vài khối mốc. Khối thô rất nhẹ, phải đo lại khi vẽ chi tiết: lượt vẽ đã dùng 377 trên mức 585.
- Điện thoại thật, nhiều người cùng qua một cổng.
- Bên trong nhà, hầm, cơ quan, quái, boss, ánh sáng hai bờ.
- Luật khóa cổng khi có boss hoặc khi bên kia chìm trong sương là việc của code game.
- Luật rơi khe về bờ trong file chạy thử là luật tạm.

## Dựng lại
Tạo `XemMap4.rbxlx` bằng `rojo build tools/map4/xem.project.json -o XemMap4.rbxlx`, mở trong Studio, rồi:

    node tools/map4/dung.mjs XemMap4 troi,dat,cong,khoi,kiem-duong,kiem-vat

`giao` dọn file trước khi đưa người đi thử. `xam` và `pha` chỉ để thử, đừng lưu sau khi chạy.
