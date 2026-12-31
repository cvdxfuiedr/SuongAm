# Map 4: khối thô

Dựng ngày 2026-12-31 theo [map4-mat-bang.md](map4-mat-bang.md). Mới là khối để thử tỉ lệ, lối đi và cổng, **chưa vẽ chi tiết**. Sếp đã duyệt và chọn gom nhà lại; phần gom ở mục "Gom nhà thành phố".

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

## Gom nhà thành phố
Làm cùng ngày, sau khi sếp duyệt. **Ảnh trong trang này chụp trước khi gom nhà**, phải chụp lại.

| Khu (Bờ Thật / Bờ Gương) | Cặp nhà | Chỗ trống giữa khu |
|---|---|---|
| Phố Thổi Kính / Phố Không Người | 36, thêm 4 lò kính | Quảng trường 76 x 80 |
| Bãi Xe Trượt Gãy / Bến Xe Trượt | 26, thêm 3 nhà ga | Quảng trường 80 x 76 |
| Nhà Hát Sập / Nhà Hát Đủ Chỗ | 24 | Vòng bán kính 80 quanh nhà hát |
| Vườn Tượng Vỡ / Vườn Tượng Thở | 29 | Quảng trường 88 x 84 |
| Đài Sao Mù / Đài Sao Sáng | 36 | Vòng bán kính 62 quanh đài |

- Mỗi dãy 2 tới 3 nhà sát nhau, hết dãy là ngõ. Ngõ hẹp nhất **20 stud**. Hai nhà hoặc sát nhau, hoặc cách ít nhất một ngõ, nên không có khe kẹt người.
- Phố chính rộng 30, chạy theo đường đi có sẵn. Phố, ngõ, quảng trường lát đá.
- Bờ Thật là phố đổ: tường cao hơn trước, mặt tiền mở ra phố, tuyết lấn lên đá.
- Ngoài năm khu, nhà lẻ gom thành xóm ba căn, cây gom thành cụm bốn. Đất giữa các khu cố ý để thoáng.
- Vị trí nhà ở `tools/map4/pho.json`. Đổi luật xếp thì sửa `xep-pho.luau`, chạy `xep-pho.mjs`, `kiem-pho.mjs`, rồi dựng lại `dat,cong,khoi`.

## Cổng Gương
![Cổng](anh-map4/05-cong-guong.jpg)

- Điểm cổng trên mặt bằng là ngã đường. Nó thành tâm **vòng trống bán kính 25** (chỗ cho món Bóng Của Mình). Khung cổng lùi ra sau 29 stud để không chắn đường.
- Cạnh mỗi cổng có một bệ phẳng để đặt rương (món Trạng thái thành), nhãn `Map4_ChoRuong`.
- Hướng và vị trí 16 cổng nằm trong `tools/map4/cong.json`, tính bằng `cho-cong.mjs`.

**Cho bên code game.** `RequestStreamAroundAsync` gọi một lần không đủ: 5 trên 8 lần thử, đất ở đầu bên kia không tới dù lệnh đã trả về. Cách dùng ở đây là `Player:AddReplicationFocus(ChoRa)`, hỏi máy người chơi đã dò thấy đất chưa, có rồi mới `PivotTo`, 3 giây sau thì `RemoveReplicationFocus`. Mã mẫu trong `tools/map4/cong.luau`.

| Thử qua cổng | Lượt | Rơi xuyên đất | Quá giờ | Đợi lâu nhất |
|---|---|---|---|---|
| Máy thường | 16 | 0 | 0 | 0,07 giây |
| Giả lập điện thoại 4 GB, mạng 3G | 16 | 0 | 0 | 1,02 giây |
| Bản cố tình bỏ bước đợi, máy yếu | 16 | 8 (bị bắt) | 0 | |
| Bấm giữ nút rồi bước qua gương | 8 | **chưa đạt**, xem dưới | | |

Số trên đo lại sau khi gom nhà, lúc máy đang khóa màn hình. Bài bấm nút ra 0/8: Studio không vẽ hình thì nút tương tác không nhận bấm. Đã thử đối chứng bằng một nút trơn không dính tới cổng, cũng không nhận. Trước khi gom nhà bài này đạt 8/8, mã cổng không đổi. Phải chạy lại khi mở khóa.

## Đã kiểm
| Bài | Kết quả |
|---|---|
| Đường, điểm, sân boss, vòng trống, hố kẹt (`kiem-duong`) | 1963 / 1963 |
| Dãy phố: ngõ từ 20, không lấn cổng, bệ rương, sân boss, trại, đường; hai bờ khớp (`kiem-pho`) | đạt, 158 cặp công trình |
| Bốn bản phố cố tình hỏng (`--hong=`) | bị bắt đủ |
| Người máy chạy mọi đường, cầu, dốc, hai chiều | 529 đoạn mỗi chiều, không kẹt |
| Năm chỗ cố tình phá (`pha`) | bị bắt đủ |
| Vật nhìn đặc mà đi xuyên được | 0 |
| Độ nặng sau khi gom nhà | **chưa đo được**, máy khóa thì Studio báo 0 |
| Nặng nhất trong 8 góc, trước khi gom nhà | máy thường 121 nghìn tam giác, 377 lượt vẽ; giả lập 4 GB 35 nghìn, 135 |

Lần đầu người máy kẹt ở nhiều cổng vì cổng dựng giữa ngã đường, bài dò tia không thấy. Đã dời cổng và thêm luật "tim đường phải thông".

## Chưa làm, chưa kiểm
- Khi mở khóa máy: chụp ảnh tầm mắt (`goc-pho.json`) và toàn cảnh, chạy lại `thu-cong-that`, đo độ nặng. Nhà dồn một chỗ nên lượt vẽ có thể tăng so với 377 (mức cho phép 585).
- Điện thoại thật, nhiều người cùng qua một cổng.
- Bên trong nhà, hầm, cơ quan, quái, boss, ánh sáng hai bờ.
- Luật khóa cổng khi có boss hoặc khi bên kia chìm trong sương là việc của code game.
- Luật rơi khe về bờ trong file chạy thử là luật tạm.

## Dựng lại
Tạo `XemMap4.rbxlx` bằng `rojo build tools/map4/xem.project.json -o XemMap4.rbxlx`, mở trong Studio, rồi:

    node tools/map4/dung.mjs XemMap4 troi,dat,cong,khoi,kiem-duong,kiem-vat

`giao` dọn file trước khi đưa người đi thử. `xam` và `pha` chỉ để thử, đừng lưu sau khi chạy.
