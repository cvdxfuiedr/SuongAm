# Map 4 "Thành Băng Gương": quái, boss, rương, đồ, cơ quan

Ngày 01/01/2027, nhánh `map4-quai-boss`. **Đây là bản nháp, sếp chưa duyệt hình.** Hình đã dựng trong Roblox Studio và xuất ra ba tệp `art/Map4_Quai.rbxm`, `art/Map4_Trum.rbxm`, `art/Map4_Do.rbxm`. Chưa nối vào game, chưa đánh thử con nào. Mọi số máu, sát thương, thời gian dưới đây là số đề xuất.

Luật gốc đã duyệt: [map4-y-tuong.md](map4-y-tuong.md). Chỗ đặt đo trên map: [map4-diem-dat.md](map4-diem-dat.md).

Bốn ảnh chụp trong map thật (bản `ce5d95a`), tầm mắt người chơi:

![Tám quái, Trại Găng Rơi, ban ngày](anh-map4/quai-1-tam-quai.jpg)
![Nữ Hoàng và năm boss nhỏ, Sân Bờ Tuyết](anh-map4/quai-2-boss.jpg)
![Rồng Sương Trắng, Sân Bờ Tuyết](anh-map4/quai-3-rong.jpg)
![Trại Cát Chảy, bờ Gương, ban đêm](anh-map4/quai-4-trai-dem.jpg)

Các ảnh sau đây vẽ bằng máy ngoài Studio, đúng khối và tỉ lệ. Chất liệu và ánh sáng chỉ gần đúng. Khối người xám bên phải để so cỡ.

![Tám quái bờ Thật](anh-map4/quai-nhap-1-bo-that.png)
![Tám quái bờ Gương](anh-map4/quai-nhap-2-bo-guong.png)
![Năm boss nhỏ và Nữ Hoàng](anh-map4/quai-nhap-4-boss.png)
![Rồng Sương Trắng](anh-map4/quai-nhap-6-rong.png)

Ảnh khác: bờ Gương lúc đêm (`quai-nhap-3`), boss lúc đêm (`quai-nhap-5`), rồng lúc ngã (`quai-nhap-7`), đồ (`quai-nhap-8`), cơ quan và rương (`quai-nhap-9`).

## Con nào dùng lại, con nào mới

| Con | Luật đánh | Hình |
|---|---|---|
| Vệ Binh Lễ `VeBinhLe` | Có sẵn | Vẽ mới |
| Kẻ Gác Quan Tài `CanhMoKiem` | Có sẵn | Vẽ mới |
| Kẻ Săn Trong Sương `KeSan` | Có sẵn | Vẽ mới |
| Nữ Hoàng Gương `NuHoangGuong` | Có sẵn | Vẽ mới, giữ y khớp cũ |
| Kiếm Sĩ Gương, Thầy Đèn Băng, Lính Vỏ Băng, Tượng Canh, Khán Giả, Thợ Kính Rỗng, Chó Kéo Xe | Mới, phần lớn ghép từ kiểu đòn đã có | Vẽ mới |
| Bóng Sau Gương, Thợ Cắt Băng, Bà Câu Bóng, Rồng Sương Trắng | Mới | Vẽ mới |

Mỗi quái thường có hai bản: tên thường là bờ Thật (sứt mẻ, đóng băng), tên thêm đuôi `_g` là bờ Gương (nguyên vẹn, mặt là tấm gương trơn). Hai bản cùng khớp, cùng bộ dáng.

## Tám quái

"Báo trước" là thời gian từ lúc bắt đầu vung tới lúc trúng. "Thêm ở bờ Gương" là đòn chỉ bản `_g` có.

### Vệ Binh Lễ (`VeBinhLe`)
- **Hình:** lính duyệt binh cao gầy, mũ lễ cao đội chùm băng, kích dài treo cờ tang.
- **Đòn:** đâm lao (`LeDam`, 0,7 giây), quét ngang (`LeQuet`, 0,72 giây). Đi thành hàng.
- **Dấu báo:** hạ mũi kích ngang tầm ngực là sắp đâm; kéo kích ra sau vai là sắp quét.
- **Thêm ở bờ Gương:** đâm hai nhát liền, nhát hai sau 0,55 giây.

### Kiếm Sĩ Gương (`KiemSiGuong`)
- **Hình:** tay kiếm áo choàng một vai, mũ vành rộng, tay trái cầm gương tròn.
- **Đòn:** đâm kiếm (0,6 giây). Giơ gương gạt đòn nhẹ rồi đâm trả sau 0,55 giây.
- **Dấu báo:** mặt gương lóe sáng lúc đang gạt. Đòn nặng phá được thế gạt và làm choáng.
- **Thêm ở bờ Gương:** gạt trúng thì bước vòng sang bên rồi mới đâm.

### Thầy Đèn Băng (`ThayDenBang`)
- **Hình:** thầy tế còng, mũ nhọn gập, gậy móc treo lồng đèn băng.
- **Đòn:** nâng đèn, vẽ ba vòng dưới chân người (vòng hiện 0,95 giây rồi cột băng `CotBangMoc` đâm lên). Bị áp sát thì vung đèn (0,7 giây) rồi lùi.
- **Dấu báo:** vòng tròn sáng dưới đất, viền khép dần. Bước ra là thoát.
- **Thêm ở bờ Gương:** vòng thứ ba hiện trước mặt hướng người đang chạy.

### Lính Vỏ Băng (`LinhVoBang`)
- **Hình:** lính gầy kẹt trong vỏ băng to bè, chùy băng mọc gai. Phần `VoBang` ẩn đi được, lộ người gầy bên trong.
- **Đòn:** bổ chùy (0,95 giây), quét chùy (0,8 giây).
- **Vỏ:** chặn 85 % đòn nhẹ. Hai đòn nặng, hoặc lửa, làm vỡ. Vỡ rồi thì choáng 1,5 giây, mất phần chặn, chạy nhanh hơn.
- **Thêm ở bờ Gương:** lúc vỡ, mảnh băng bắn vòng 7 stud sau 0,6 giây.

### Tượng Canh (`TuongCanh`)
- **Hình:** tượng đá có cánh, hai tay che mặt. Bờ Thật gãy một cánh.
- **Cách chơi:** không đi, không đánh. Người vào gần 16 stud thì buông tay, ngửa cổ hú 1,8 giây; hú xong cả trại và trại gần nhất kéo tới.
- **Dấu báo:** bụi đá rơi, tay rời khỏi mặt. Đánh trúng lúc đang hú là đứt. Đập vỡ trước khi nó tỉnh thì yên.
- **Thêm ở bờ Gương:** tỉnh ở 20 stud.

### Khán Giả (`KhanGia`)
- **Hình:** người xem hát cổ áo xòe như quạt, mặt nạ sứ, tay dài có vuốt băng.
- **Cách chơi:** ngồi yên. Có ai ra đòn trong 14 stud thì cả hàng đứng dậy (0,8 giây). Đi ngang không đánh thì không sao.
- **Đòn:** chụp hai tay (0,75 giây), cào (0,6 giây).
- **Thêm ở bờ Gương:** vỗ tay khi có người ngã, 5 giây sau đó cả hàng đánh nhanh hơn 10 %.

### Thợ Kính Rỗng (`ThoKinhRong`)
- **Hình:** thợ thổi kính, lồng ngực là bầu kính rỗng, lưng đeo giá bình, tay cầm ống thổi dài.
- **Đòn:** ném bình `BinhKinhNem` (0,9 giây, bay 0,9 giây, có vòng báo chỗ rơi), để lại vùng cháy bán kính 4 trong 4 giây. Áp sát thì thọc ống (0,7 giây).
- **Dấu báo:** với tay ra sau lưng rút bình.
- **Thêm ở bờ Gương:** ném hai bình, chỗ rơi cách nhau.

### Chó Kéo Xe (`ChoKeoXe`)
- **Hình:** chó gầy trơ sườn, bờm nhũ băng, còn đeo ách và hai càng xe gãy.
- **Đòn:** vồ thẳng (0,6 giây). Luôn đi đôi, con thứ hai chỉ vồ sau con thứ nhất ít nhất 0,8 giây.
- **Dấu báo:** hạ đầu, cào chân trước.
- **Thêm ở bờ Gương:** vồ hụt thì xoay lại vồ thêm một lần.

## Năm boss nhỏ

| Con | Chỗ | Đòn và dấu báo | Cách thắng |
|---|---|---|---|
| **Kẻ Gác Quan Tài** `CanhMoKiem`: tang phục, cõng quan tài, kiếm dài | Nhà Hát Sập (-404; 1200) | Giữ luật cũ: chuỗi ba nhát, xoay, lao, gạt đòn nhẹ | Đòn nặng phá thế gạt |
| **Kẻ Săn Trong Sương** `KeSan`: khoác da sói trắng, lưng treo bẫy, dao răng cưa | Vườn Tượng Thở (528; -1065) | Giữ luật cũ: chém, vòng, lao, bám một người | Cả đội đỡ cho người bị bám |
| **Bóng Sau Gương** `BongSauGuong`: bóng đen đeo khung gương vỡ | Nhà Hát Đủ Chỗ (-1081; -660) | Tách ba bóng. Chỉ bóng thật in dấu chân. Đâm lao (0,75 giây), chém chéo (0,65 giây). Bóng giả đánh bằng nửa sát thương | Tìm dấu chân, đánh đúng con thật thì cả ba khựng 2 giây. 20 giây sau tách lại |
| **Thợ Cắt Băng** `ThoCatBang`: lão thợ hộ pháp cõng tảng băng, cưa dài | Vườn Tượng Vỡ (1089; 476) | Quét cưa 200 độ (1,1 giây, tầm 15), bổ dọc (1,2 giây, cưa kẹt dưới đất 1,5 giây), ném tảng băng (1,1 giây, có vòng báo) | Đánh lúc cưa kẹt. Chậm mà rộng, lùi không kịp thì lăn xuyên qua |
| **Bà Câu Bóng** `BaCauBong`: bà lão gù, giỏ đầy mặt nạ, cần câu dài | Hồ Gương (-658; 239) | Quăng lưỡi `MocCauNem` theo đường thẳng (1,0 giây, tầm 26), trúng thì kéo lại gần rồi quất cần (0,7 giây). Gõ cần xuống băng, ba lỗ băng nổ (0,95 giây) | Né ngang là hụt. Hụt thì bà gỡ dây 1,8 giây |

## Boss đêm: Rồng Sương Trắng (`RongSuongTrang`)
- **Màu:** vảy trắng xám ngả băng, màng cánh xanh băng đục, sừng xám nâu.
- **Cỡ:** dài khoảng 36 stud, vai cao 10, cánh dang 40. Sân trống 120 đủ chỗ xoay.
- **Bốn còng băng ở chân** (`BangTT`, `BangTP`, `BangST`, `BangSP`): mỗi còng chịu 6 % máu tối đa. Vỡ hai còng thì rồng ngã 7 giây, đầu hạ xuống đất, đánh vào đầu đau gấp rưỡi. Dậy xong, hai còng đó đông lại sau 25 giây.
- **Đòn pha 1:** vồ chân trước (0,8 giây), quật đuôi ra sau (0,9 giây, chỉ khi có người đứng sau), táp (0,7 giây).
- **Ẩn vào sương:** gầm 1,2 giây rồi mờ đi 4 giây, hai mắt vẫn sáng. Hiện lại ở mép sân, hít vào 1,4 giây rồi quét hơi lạnh 120 độ, tầm 34. Đứng sát chân nó hoặc sau lưng thì không trúng.
- **Pha 2 (còn nửa máu):** đập cánh đẩy người ra (1,0 giây), quét hơi lạnh hai chiều, chiều về sau 0,9 giây.
- **Trong trận:** cổng tắt như luật chung.

## Trùm: Nữ Hoàng Gương (`NuHoangGuong`)
- Giữ nguyên đòn, máu và khớp đang có: lướt chém, biến mất, tách ba hình.
- **Thêm theo ý tưởng đã duyệt:** mở trận có ba bóng hầu (dùng hình `VeBinhLe_g`). Cả đội dọn đủ một cặp trại soi nhau thì bớt một bóng, tối đa bớt ba.
- Bóng hầu có 60 % máu Vệ Binh Lễ, không hồi lại khi đã chết.

## Quái ở từng trại

Máy chia bằng `tools/map4/moc-quai.mjs`, ghi vào `tools/map4/moc-quai.json` kèm tọa độ. Luật chia: hai trại soi nhau và hai trại gần nhau không cùng quái chính; trại cách cửa xuất phát dưới 330 stud chỉ có ba con và không có loại khó; Khán Giả chỉ ở quanh nhà hát, Tượng Canh chỉ ở quanh vườn tượng; chó luôn đủ đôi. Sáu trại rộng nhất là trại lớn, thêm một con.

| Con | Bờ Thật | Bờ Gương | Cả map |
|---|---|---|---|
| Vệ Binh Lễ | 21 | 25 | 46 |
| Kiếm Sĩ Gương | 10 | 13 | 23 |
| Thầy Đèn Băng | 3 | 6 | 9 |
| Lính Vỏ Băng | 12 | 10 | 22 |
| Tượng Canh | 4 | 2 | 6 |
| Khán Giả | 5 | 15 | 20 |
| Thợ Kính Rỗng | 11 | 11 | 22 |
| Chó Kéo Xe | 14 | 10 | 24 |
| **Cộng** | **80** | **92** | **172** |

| Trại bờ Thật | Quái | Trại soi bờ Gương | Quái |
|---|---|---|---|
| Trại Bếp Nguội | Khán Giả 3, Kiếm Sĩ Gương 1 | Trại Bếp Đỏ Lửa | Thầy Đèn Băng 1, Vệ Binh Lễ 3 |
| Trại Ống Thổi | Tượng Canh 1, Kiếm Sĩ Gương 2 | Trại Ống Hát | Lính Vỏ Băng 2, Thợ Kính Rỗng 2 |
| Trại Thùng Cát (lớn) | Thầy Đèn Băng 1, Lính Vỏ Băng 3 | Trại Cát Chảy (lớn) | Kiếm Sĩ Gương 3, Chó Kéo Xe 2 |
| Trại Gương Úp | Vệ Binh Lễ 3, Tượng Canh 1 | Trại Gương Ngửa | Tượng Canh 1, Lính Vỏ Băng 2 |
| Trại Đèn Tắt | Vệ Binh Lễ 1, Chó Kéo Xe 2 | Trại Đèn Tỏ | Khán Giả 2, Vệ Binh Lễ 1 |
| Trại Găng Rơi | Kiếm Sĩ Gương 1, Vệ Binh Lễ 2 | Trại Bàn Tay | Khán Giả 4, Thầy Đèn Băng 1 |
| Trại Ghế Gãy (lớn) | Kiếm Sĩ Gương 2, Thợ Kính Rỗng 2 | Trại Ghế Chờ | Tượng Canh 1, Lính Vỏ Băng 2 |
| Trại Màn Rách | Kiếm Sĩ Gương 2, Thợ Kính Rỗng 1 | Trại Màn Nhung | Thợ Kính Rỗng 2, Kiếm Sĩ Gương 2 |
| Trại Khay Vỡ | Thầy Đèn Băng 1, Lính Vỏ Băng 2 | Trại Khay Bạc | Khán Giả 4, Kiếm Sĩ Gương 1 |
| Trại Xích Rỉ | Tượng Canh 1, Kiếm Sĩ Gương 2 | Trại Xích Kêu | Lính Vỏ Băng 2, Thợ Kính Rỗng 2 |
| Trại Móng Ngựa | Thợ Kính Rỗng 2, Lính Vỏ Băng 1 | Trại Ngựa Đá | Thầy Đèn Băng 1, Vệ Binh Lễ 3 |
| Trại Củi Ướt | Vệ Binh Lễ 2, Thợ Kính Rỗng 1 | Trại Củi Reo | Thợ Kính Rỗng 1, Chó Kéo Xe 2 |
| Trại Tuyết Đỏ (lớn) | Khán Giả 2, Vệ Binh Lễ 2 | Trại Tuyết Đen (lớn) | Chó Kéo Xe 2, Vệ Binh Lễ 2 |
| Trại Cột Xiêu | Vệ Binh Lễ 2, Thợ Kính Rỗng 1 | Trại Cột Thẳng | Thợ Kính Rỗng 1, Vệ Binh Lễ 2 |
| Trại Rìu Băng | Vệ Binh Lễ 2, Lính Vỏ Băng 1 | Trại Rìu Treo | Thầy Đèn Băng 1, Kiếm Sĩ Gương 2 |
| Trại Khăn Tang | Chó Kéo Xe 2, Lính Vỏ Băng 1 | Trại Khăn Cưới | Vệ Binh Lễ 3, Kiếm Sĩ Gương 1 |
| Trại Bát Không | Vệ Binh Lễ 3, Thầy Đèn Băng 1 | Trại Bát Đầy | Thầy Đèn Băng 1, Vệ Binh Lễ 3 |
| Trại Tủ Đổ | Lính Vỏ Băng 2, Chó Kéo Xe 2 | Trại Tủ Khóa | Kiếm Sĩ Gương 2, Vệ Binh Lễ 2 |
| Trại Đinh Cong | Tượng Canh 1, Chó Kéo Xe 2 | Trại Đinh Sáng | Lính Vỏ Băng 2, Thợ Kính Rỗng 2 |
| Trại Cửa Kẹt | Thợ Kính Rỗng 1, Vệ Binh Lễ 2 | Trại Cửa Hé | Chó Kéo Xe 2, Vệ Binh Lễ 1 |
| Trại Mái Lật | Thợ Kính Rỗng 1, Vệ Binh Lễ 2 | Trại Mái Hiên | Vệ Binh Lễ 2, Thợ Kính Rỗng 1 |
| Trại Lều Sụp | Chó Kéo Xe 2, Thợ Kính Rỗng 1 | Trại Lều Kín (lớn) | Khán Giả 5, Thầy Đèn Băng 1 |
| Trại Bậc Mòn | Lính Vỏ Băng 2, Chó Kéo Xe 2 | Trại Bậc Mới | Kiếm Sĩ Gương 2, Vệ Binh Lễ 2 |
| Trại Bao Muối | Thợ Kính Rỗng 1, Chó Kéo Xe 2 | Trại Bao Thư | Chó Kéo Xe 2, Vệ Binh Lễ 1 |

Khi đã dọn một trại, trại soi còn nửa quân: bỏ quái phụ trước, rồi bỏ quái chính, làm tròn lên. Trại lớn vẫn theo luật này.

## Rương (42)

Không tính hòm do boss nhỏ để lại. Mọi rương cách nhau từ 60 stud.

| Chỗ | Bờ | Kiểu | Bậc | x; y; z |
|---|---|---|---|---|
| Trại Gương Úp | Thật | đôi cặp 1 | 2 | 282; 12; 412 |
| Trại Gương Ngửa | Gương | đôi cặp 1 | 3 | -33; 12; -494 |
| Trại Cột Xiêu | Thật | đôi cặp 2 | 2 | 1296; 40; 288 |
| Trại Cột Thẳng | Gương | đôi cặp 2 | 3 | 806; 40; -1055 |
| Trại Bát Không | Thật | đôi cặp 3 | 2 | -992; 12; 609 |
| Trại Bát Đầy | Gương | đôi cặp 3 | 3 | -1153; 12; 169 |
| Hầm Lò Kính | Thật | phòng ẩn | 3 | -180; 12; 470 |
| Hầm Lò Kính (gương) | Gương | phòng ẩn | 3 | -440; 12; -244 |
| Phòng Hóa Trang | Thật | phòng ẩn | 3 | -517; 40; 1210 |
| Phòng Hóa Trang (gương) | Gương | phòng ẩn | 3 | -1174; 40; -594 |
| Kho Đá Lạnh | Thật | phòng ẩn | 3 | 693; 12; 120 |
| Kho Đá Lạnh (gương) | Gương | phòng ẩn | 3 | 454; 12; -538 |
| Cổng Cuối Tây | Thật | gỗ | 1 | -1044; 12; 961 |
| Cổng Cuối Tây | Gương | quý | 2 | -1416; 12; -64 |
| Cổng Cuối Đông | Thật | gỗ | 1 | 1428; 12; 38 |
| Cổng Cuối Đông | Gương | quý | 2 | 1067; 12; -943 |
| Cổng Đài Sao | Thật | gỗ | 1 | 571; 72; 1145 |
| Cổng Đài Sao | Gương | quý | 2 | -302; 72; -1310 |
| Trại Ống Thổi | Thật | gỗ | 1 | 1274; 72,4; 1031 |
| Trại Bao Thư | Gương | gỗ | 2 | -933; 72; -1231 |
| Trại Bao Muối | Thật | gỗ | 1 | 81; 72,3; 1611 |
| Trại Ống Hát | Gương | gỗ | 2 | 285; 72; -1610 |
| Trại Thùng Cát | Thật | gỗ | 1 | 93; 40; 1120 |
| Trại Bàn Tay | Gương | gỗ | 2 | -701; 40; -592 |
| Trại Móng Ngựa | Thật | gỗ | 1 | -506; 12; 773 |
| Trại Tủ Khóa | Gương | gỗ | 2 | 77; 40; -1088 |
| Trại Xích Rỉ | Thật | gỗ | 1 | 667; 40; 592 |
| Trại Ngựa Đá | Gương | gỗ | 2 | -887; 12; -268 |
| Trại Đèn Tắt | Thật | gỗ | 1 | -482; 73,4; 1554 |
| Trại Rìu Treo | Gương | gỗ | 2 | -374; 40; -924 |
| Trại Khăn Tang | Thật | gỗ | 1 | 398; -0,3; -13 |
| Trại Đèn Tỏ | Gương | gỗ | 2 | -1366; 73,4; -922 |
| Trại Ghế Gãy | Thật | gỗ | 1 | 926; 12; -99 |
| Trại Ghế Chờ | Gương | gỗ | 2 | 789; 12; -517 |
| Trại Màn Rách | Thật | gỗ | 1 | 1048; 72,2; 1253 |
| Trại Tuyết Đen | Gương | gỗ | 2 | -1497; 40; -366 |
| Trại Găng Rơi | Thật | gỗ | 1 | -140; 40; 907 |
| Trại Màn Nhung | Gương | gỗ | 2 | 6; 72; -1615 |
| Trại Tuyết Đỏ | Thật | gỗ | 1 | -972; 41,3; 1256 |
| Trại Khay Bạc | Gương | gỗ | 2 | -906; 72; -922 |
| Trại Khay Vỡ | Thật | gỗ | 1 | -85; 72; 1333 |
| Trại Củi Reo | Gương | gỗ | 2 | 553; 72; -1516 |

- **Rương đôi:** ba cặp, ở hai trại soi nhau. Mở một cái thì cái kia đóng hẳn. Cái bờ Thật (`RuongDoiThat`) có ô kính trên nắp, lại gần hiện tên món. Cái bờ Gương (`RuongDoiGuong`) bịt kín, món cao hơn một bậc.
- **Phòng ẩn:** sáu phòng, tọa độ trong bảng là giữa phòng. Lúc ghép phải đặt sát tường trong.

## Cơ quan

| Cơ quan | Đặt ở | Bờ | x; y; z | Mở cửa |
|---|---|---|---|---|
| Gương xoay | Phố Không Người | Gương | -517; 12; -280 | Hầm Lò Kính |
| Gương xoay | Bến Xe Trượt | Gương | 383; 12; -586 | Kho Đá Lạnh |
| Gương xoay | Nhà Hát Đủ Chỗ | Gương | -1097; 40; -558 | Phòng Hóa Trang |
| Cần cửa kẹt | Phố Thổi Kính | Thật | -198; 12; 578 | Hầm Lò Kính (gương) |
| Cần cửa kẹt | Bãi Xe Trượt Gãy | Thật | 648; 12; 241 | Kho Đá Lạnh (gương) |
| Cần cửa kẹt | Nhà Hát Sập | Thật | -451; 40; 1164 | Phòng Hóa Trang (gương) |

- Chia như vậy để đúng luật "cửa kẹt bên này mở từ bên kia", và ba chỗ gương xoay đều có việc.
- **Gương xoay** (`GuongXoay`): giữ nút để xoay từng nấc 45 độ, tám nấc. Đúng nấc thì phần `Vien` sáng, cửa bờ kia mở cho cả đội. Nấc đúng bốc theo trận, không trùng nấc lúc đầu.
- **Cần cửa kẹt** (`CanCuaKet`): kéo một lần, cửa mở tới hết trận.
- **Băng treo** (`BangTreo`): đánh hoặc bắn trúng thì phần `Bang` rơi sau 0,9 giây, vòng báo bán kính 5. Trúng quái 120 sát thương, trúng người 25. **Chưa chọn chỗ đặt**, vì phải đo trần và vòm trong Studio. Dự kiến sáu cái: hai ở mỗi nhà hát, một ở mỗi kho đá lạnh.
- Thứ rơi, thứ ném không chặn đường. Gương xoay và cần có chân đế cần khối chặn, tên khối đừng đặt `Chan`.

### Sự kiện
- **Đảo Gương** (60 giây, báo trước 15 giây): hai bờ đổi ánh sáng và độ mạnh.
- **Đoàn xe trượt ma:** bốn Chó Kéo Xe chạy trước một xe trượt dọc hồ. Chặn được thì có rương quý bậc 2.
- **Đêm diễn cuối:** giữ sân khấu Nhà Hát ba lượt: 4 Khán Giả; 3 Khán Giả và 1 Thầy Đèn Băng; 2 Kiếm Sĩ Gương và 3 Khán Giả.
- **Trạng thái thành** (bốc một trong ba lúc mở trận): *Đêm Diễn* thì sự kiện nhà hát chắc chắn có. *Gương Nứt* thì hai cặp cổng hỏng, mỗi cổng hỏng thêm một rương gỗ (bậc 1 bờ Thật, bậc 2 bờ Gương). *Hồ Tĩnh* thì xe trượt ma chắc chắn chạy, mỗi trại sát hồ thêm một con.
- **Bóng Của Mình:** một trong tám cặp cổng lệch nhịp. Gọi ra thì đánh với bóng mang hình và vũ khí của mình.

## Vũ khí, món dùng, bùa

| Món | Tên hình | Tác dụng đề xuất | Rơi từ |
|---|---|---|---|
| **Kiếm Cong** | `KiemCong` | Khung giờ đỡ chuẩn dài hơn 30 %. Sát thương nhẹ hơn Gươm Dài khoảng 8 % | Ba món boss nhỏ, rương bậc 2 trở lên |
| **Đá Sưởi** | `DaSuoi` | Đặt xuống thành vùng bán kính 8 trong 6 giây, hồi 4 % máu mỗi giây cho cả đội. Mang nhiều nhất 2 | Quái, thùng, rương, quầy |
| **Bột Soi** | `BotSoi` | Lộ tường giả và dấu chân Bóng Sau Gương trong 40 stud, 12 giây | Rương, quầy |
| Bùa **Mảnh Gương Nứt** | `BuaManhGuongNut` | Đỡ chuẩn trả lại 40 % sát thương, quá 60 thì thôi tăng | Boss nhỏ |
| Bùa **Bạn Soi** | `BuaBanSoi` | Dùng cổng xong, đòn đầu trong 8 giây mạnh hơn 35 % | Boss nhỏ bờ Gương |

## Cân bằng so với Map 1 tới 3

Số Map 1 tới 3 đọc từ code nhánh `map3-co-che`. Quái bờ Gương: máu nhân 1,15 và sát thương nhân 1,1 so với bảng này.

| Con | Máu | Hệ số sát thương | Trụ | So với |
|---|---|---|---|---|
| Vệ Binh Lễ | 100 | 1,1 | 22 | Bản gốc 120 và 1,5 là lính sân lâu đài, để nguyên thì người mới vào Map 4 chết quá nhanh |
| Kiếm Sĩ Gương | 110 | 1,1 | 24 | Lính Chèo Thuyền 108 và 1,05 |
| Thầy Đèn Băng | 75 | 1 | 16 | Kẻ Gài Bẫy 80 và 1 |
| Lính Vỏ Băng | 120, vỏ 60 | 1,15 | 32 | Kẻ Giữ Cống 150 và 1,15 |
| Tượng Canh | 70 | không đánh | 99 | Kẻ Thổi Kèn 42. Máu cao hơn vì đứng im |
| Khán Giả | 70 | 1 | 14 | Lính thường 90. Ít máu hơn vì dậy cả hàng |
| Thợ Kính Rỗng | 85 | 1 | 18 | Thợ Ném Rìu 100 và 1,1 |
| Chó Kéo Xe | 55 | 1,05 | 12 | Chó Tro 45 |
| Kẻ Gác Quan Tài | 1.150 | 1,5 | 78 | Map 1 là 790 và 1,45 |
| Kẻ Săn Trong Sương | 1.250 | 1,5 | 74 | Map 1 là 900 và 1,4 |
| Bóng Sau Gương | 1.100 | 1,5 | 70 | Boss nhỏ Map 3 là 1.200 và 1,5 |
| Thợ Cắt Băng | 1.450 | 1,55 | 96 | Map 2 từ 1.150 tới 2.000 |
| Bà Câu Bóng | 1.200 | 1,5 | 76 | Mụ Lưới Chìm 1.200 và 1,5 |
| Rồng Sương Trắng | 3.700, nhân 1 / 1,95 / 3,1 theo số người | | 120 | Lão Lái Đò Chìm 3.500 |
| Nữ Hoàng Gương | 5.300, giữ nguyên | | | Mẹ Đầm Lầy 5.300 |

- **Lượng quái:** 172 con, trong khoảng 170 tới 200 của kế hoạch. **Rương:** 42, trong khoảng 38 tới 45.
- **Bờ Thật dễ, bờ Gương khó:** 80 con so với 92 con, rương bậc 1 so với bậc 2. Đội yếu ở hết bờ Thật vẫn đủ đồ cho đêm 1.
- **Lúc đông:** trại nhiều nhất sáu con. Luật hai con cận chiến và một con đánh xa ra đòn cùng lúc giữ như cũ.
- **Mọi đòn báo trước ít nhất 0,55 giây**, trên mức tối thiểu 0,5 giây của quái.
- **Chỗ em lo nhất:** Khán Giả và Tượng Canh ở trại gần nhau có thể kéo quá đông. Khi đánh thử phải đếm số con cùng đuổi một người.

## Cần bên code đồng ý

Phần này em chưa làm và không sửa `src/`.

**Chỉ thêm số và tên** (kiểu đòn đã có):
1. Thêm `Map4_Quai`, `Map4_Trum`, `Map4_Do` vào chỗ tìm hình. `VeBinhLe`, `CanhMoKiem`, `KeSan`, `NuHoangGuong` trùng tên hình cũ, nên ở Map 4 phải tìm thư mục Map 4 trước.
2. Quái ở trại bờ Gương lấy hình có đuôi `_g`, cộng hệ số ở trên.
3. Số riêng của Map 4 cho ba con dùng lại: thêm dòng `[4]` vào `CO_MAP`, `DON_MAP` của `MobConfig`.
4. Bộ phận riêng: `VoBang` gắn `Than`. Rồng: `Co` gắn `Than`, `Dau` gắn `Co`, `Ham` gắn `Dau`, cánh và đuôi gắn `Than`, mỗi còng gắn chân cùng bên.
5. `LootLogic.RIENG[4]`, `DoDungLogic.RIENG[4]`, và phần `bua` theo mẫu Map 3.
6. `workspace.Map4` vào `Mobs.luau`, `"Map4"` vào `MatDat.luau` (đã ghi ở [map4-ban-giao.md](map4-ban-giao.md)).
7. Mốc `Trai1` tới `Trai48`, rương, cơ quan: sinh từ `tools/map4/moc-quai.json` theo cách `tools/dam-moc.mjs` của Map 3.

| Con | Kiểu đòn đã có dùng được |
|---|---|
| Kiếm Sĩ Gương | `block` như Kẻ Gác Quan Tài |
| Thầy Đèn Băng | `lua` như `DenRoi`, đổi lửa thành cột băng |
| Lính Vỏ Băng | `block` với `luon`, cộng `sot` để vỡ phần `VoBang` |
| Tượng Canh | `ken` và `rinh`, tốc độ đi bằng 0 |
| Thợ Kính Rỗng | `lua` một chỗ, cộng vùng cháy để lại |
| Chó Kéo Xe | `dash` như Chó Tro |
| Thợ Cắt Băng | `cone`, `lua` |
| Còng băng của rồng | `sot` bốn phần |

**Cần luật mới, phải bàn:**
1. Dọn trại thì trại soi còn nửa quân. Trại soi đang đánh dở thì không bớt.
2. Rương đôi khóa nhau. Hai người mở cùng lúc thì người bấm trước được.
3. Khán Giả dậy khi có người ra đòn gần, không phải khi thấy người.
4. Bóng Sau Gương: ba bóng, dấu chân chỉ ở con thật, máu chung.
5. Bà Câu Bóng: đòn kéo người theo đường thẳng. Map 3 có `keo`, cần xem có dùng lại được không.
6. Rồng: ngã khi vỡ hai còng, đầu thành chỗ yếu, ẩn rồi hiện ở mép sân, vùng trúng đòn dài.
7. Nữ Hoàng: số bóng hầu theo cặp trại đã dọn.
8. Gương xoay, cần cửa kẹt, băng treo, ba sự kiện, trạng thái thành.
9. Bóng Của Mình: bóng đánh giúp trong trận đêm là **đồng minh**, game chưa có. Làm sau cùng cũng được, thiếu nó map vẫn chơi đủ.
10. Trùm bản Đêm Đen (món 7): chưa thiết kế ở đây, chờ bàn.

## Cách ráp
- Mỗi con là một `Model`, mỗi bộ phận là `Model` con có `Khop` ở tâm xoay. Chân ở y = 0, mặt nhìn -Z, tay phải ở +X. Góc mẫu ở `tools/map4/quai4-dang.luau` và `boss4-dang.luau`.
- Vũ khí của người vẽ đứng, lưỡi lên trên. Riêng `Guom` của Nữ Hoàng vẽ chúc xuống như bản cũ.
- `KiemCong` có `Khop` ở chỗ nắm; lúc đưa vào game đổi thành khối `Cam` như vũ khí khác. Món dùng và bùa đổi `Khop` thành `Goc`.

| Con | Cao (stud) | Khối | Tam giác (đo trong Studio) | Khớp (x; y; z) |
|---|---|---|---|---|
| `VeBinhLe` | 10,3 | 29 | 3.752 | Than (0; 2,8; 0), Dau (0; 5,3; -0,05), TayTrai (-0,9; 4,95; 0), TayPhai (0,9; 4,95; 0), ChanTrai (-0,42; 2,8; 0), ChanPhai (0,42; 2,8; 0), VuKhi (1,43; 2,2; -0,44) |
| `KiemSiGuong` | 7,9 | 28 | 5.290 | Than (0; 2,8; 0), Dau (0; 5,35; 0), TayTrai (-0,9; 4,95; 0), TayPhai (0,9; 4,95; 0), ChanTrai (-0,42; 2,8; 0), ChanPhai (0,42; 2,8; 0), VuKhi (1,43; 2,2; -0,44) |
| `LinhVoBang` | 7,5 | 24 | 4.560 | Than (0; 2,8; 0), VoBang (0; 4; 0), Dau (0; 5,3; -0,1), TayTrai (-0,9; 4,95; 0), TayPhai (0,9; 4,95; 0), ChanTrai (-0,42; 2,8; 0), ChanPhai (0,42; 2,8; 0), VuKhi (1,43; 2,2; -0,44) |
| `ChoKeoXe` | 3,8 | 23 | 2.676 | Than (0; 2,1; 0), Dau (0; 2,5; -1,2), ChanTT (-0,5; 2,1; -0,9), ChanTP (0,5; 2,1; -0,9), ChanST (-0,42; 2,1; 1,2), ChanSP (0,42; 2,1; 1,2), Duoi (0; 2,3; 1,5) |
| `ThayDenBang` | 9,2 | 23 | 4.346 | Than (0; 2,8; 0), Dau (0; 5,05; -0,15), TayTrai (-0,9; 4,75; 0), TayPhai (0,9; 4,75; 0), ChanTrai (-0,42; 2,8; 0), ChanPhai (0,42; 2,8; 0), VuKhi (1,43; 2,2; -0,44) |
| `TuongCanh` | 7,9 | 9 | 2.892 | Than (0; 2,8; 0), Dau (0; 5,3; 0), TayTrai (-0,9; 4,95; 0), TayPhai (0,9; 4,95; 0), ChanTrai (-0,42; 2,8; 0), ChanPhai (0,42; 2,8; 0) |
| `KhanGia` | 8,3 | 20 | 2.638 | Than (0; 2,8; 0), Dau (0; 5,2; 0), TayTrai (-0,9; 4,95; 0), TayPhai (0,9; 4,95; 0), ChanTrai (-0,42; 2,8; 0), ChanPhai (0,42; 2,8; 0) |
| `ThoKinhRong` | 8,7 | 26 | 4.246 | Than (0; 2,8; 0), Dau (0; 5,3; 0), TayTrai (-0,9; 4,95; 0), TayPhai (0,9; 4,95; 0), ChanTrai (-0,42; 2,8; 0), ChanPhai (0,42; 2,8; 0), VuKhi (1,43; 2,2; -0,44) |
| `CanhMoKiem` | 11,8 | 28 | 4.026 | Than (0; 3,64; 0), Dau (0; 6,955; -0,065), TayTrai (-1,17; 6,435; 0), TayPhai (1,17; 6,435; 0), ChanTrai (-0,546; 3,64; 0), ChanPhai (0,546; 3,64; 0), VuKhi (1,859; 2,86; -0,572) |
| `KeSan` | 10,4 | 28 | 5.602 | Than (0; 3,64; 0), Dau (0; 6,955; -0,065), TayTrai (-1,17; 6,435; 0), TayPhai (1,17; 6,435; 0), ChanTrai (-0,546; 3,64; 0), ChanPhai (0,546; 3,64; 0), VuKhi (1,859; 2,86; -0,572) |
| `BongSauGuong` | 12,6 | 25 | 3.814 | Than (0; 3,78; 0), Dau (0; 7,223; 0), TayTrai (-1,215; 6,683; 0), TayPhai (1,215; 6,683; 0), ChanTrai (-0,567; 3,78; 0), ChanPhai (0,567; 3,78; 0), VuKhi (1,931; 2,97; -0,594) |
| `ThoCatBang` | 15,2 | 25 | 4.446 | Than (0; 4,2; 0), Dau (0; 8,175; -0,375), TayTrai (-1,425; 7,425; 0), TayPhai (1,425; 7,425; 0), ChanTrai (-0,75; 4,2; 0), ChanPhai (0,75; 4,2; 0), VuKhi (2,445; 3,15; -0,69) |
| `BaCauBong` | 16,7 | 24 | 7.932 | Than (0; 3,64; 0), Dau (0; 6,65; -0,49), TayTrai (-1,19; 6,44; -0,14), TayPhai (1,19; 6,44; -0,14), ChanTrai (-0,588; 3,64; 0), ChanPhai (0,588; 3,64; 0), VuKhi (2,002; 3,01; -0,644) |
| `NuHoangGuong` | 14,6 | 52 | 9.142 | Vay (0; 5,4; 0), Than (0; 5,4; 0), Dau (0; 9,2; 0), Vong (0; 8,4; 1,5), TayTrai (-1,4; 8,4; 0), TayPhai (1,4; 8,4; 0), Guom (1,8; 4,8; 0) |
| `RongSuongTrang` | 18,3 | 40 | 16.508 | Than (0; 7,4; 0), Co (0; 8,6; -4,8), Dau (0; 14,1; -9,5), Ham (0; 13,7; -10,6), ChanTT (-1,7; 7,6; -3,8), ChanTP (1,7; 7,6; -3,8), ChanST (-1,4; 7; 4,2), ChanSP (1,4; 7; 4,2), BangTT (-3,3; 1,9; -4,2), BangTP (3,3; 1,9; -4,2), BangST (-3,2; 1,8; 5,1), BangSP (3,2; 1,8; 5,1), Duoi (0; 7,3; 5,8), CanhTrai (-1,2; 9,3; -2,2), CanhPhai (1,2; 9,3; -2,2) |
| `BinhKinhNem` | 1,5 | 4 | 444 | Than (0; 0,6; 0) |
| `MocCauNem` | 3,0 | 2 | 640 | Than (0; 1,5; 0) |
| `CotBangMoc` | 6,2 | 1 | 306 | Than (0; 0; 0) |
| `GuongXoay` | 11,3 | 10 | 2.448 | De (0; 0; 0), Guong (0; 2,3; 0), Kinh (0; 6,9; 0), Vien (0; 6,9; 0) |
| `BangTreo` | 12,0 | 6 | 864 | Treo (0; 12; 0), Bang (0; 9,6; 0) |
| `CanCuaKet` | 5,6 | 6 | 512 | De (0; 0; 0), Can (0; 2,2; 0) |
| `RuongDoiThat` | 3,8 | 13 | 916 | Than (0; 0; 0), Nap (0; 2,15; 1,2) |
| `RuongDoiGuong` | 4,3 | 9 | 1.920 | Than (0; 0; 0), Nap (0; 2,15; 1,2) |
| `KiemCong` | 4,5 | 7 | 684 | Than (0; 0; 0) |
| `DaSuoi` | 1,2 | 3 | 632 | Than (0; 0,5; 0) |
| `BotSoi` | 1,4 | 3 | 794 | Than (0; 0,5; 0) |
| `BuaManhGuongNut` | 2,6 | 4 | 392 | Than (0; 0,8; 0) |
| `BuaBanSoi` | 2,5 | 4 | 608 | Than (0; 0,8; 0) |

Con nặng nhất là rồng, 16.508 tam giác, dưới trần 50.000. Quái nặng nhất 5.382.

## Dựng và kiểm lại

| Lệnh | Việc |
|---|---|
| `node tools/map4/xem-ngoai.mjs ra.png "VeBinhLe:Dung,KeSan:Chem:40" 8` | Xem hình không cần Studio. `DEN=1` tô đen soi dáng, `DEM=1` ánh trăng |
| `node tools/map4/kiem-quai4.mjs` | Kiểm đủ 36 hình |
| `node tools/map4/chup4.mjs QuaiMap4 phan quai4-linh-1,do-quai4` | Dựng, đo trong Studio (cửa sổ phải đang mở) |
| `node tools/map4/chup4.mjs QuaiMap4 chup tools/map4/goc-quai4.json tmp/a` | Chụp trong map thật, ngày và đêm |
| `node tools/map4/moc-quai.mjs` | Chia lại trại, rương. `--kiem` chỉ kiểm, `--hong` thử bài kiểm |

Mã vẽ: `quai4-linh-1`, `quai4-linh-2` (quái), `boss4-nguoi` (năm boss nhỏ), `boss4-rong`, `boss4-nu-hoang`, `do4-vat` (đồ, cơ quan, rương). Dựng trong Studio: nạp các phần đó rồi `quai4-xem`, giống cách làm của Map 3.

## Đã kiểm
- 36 hình dựng hết bằng Studio giả: đủ bộ phận và khớp, không khối lơ lửng, chân chạm đất, dưới 50 khối mỗi quái, khớp Nữ Hoàng đúng bản cũ. Làm hỏng cố ý 13 kiểu, bắt được cả 13.
- Trong Studio (02/01/2027): dựng đủ 36 hình, không khối lơ lửng, chân chạm đất, không khối nào va chạm.
- Bảng chia trại, rương, cơ quan đúng luật. Làm hỏng cố ý 21 kiểu, bắt được cả 21.

## Chưa làm, chưa thử
- Mới chụp vài cảnh trong map. Còn phải soi từng boss ở đúng chỗ của nó, ngày và đêm.
- Chỗ đặt băng treo. Ba chỗ gương xoay và ba cần kéo lấy từ điểm trống đã đo, nhưng chưa thử đặt thật.
- Quái sinh ra và đuổi được ở mọi trại, boss không kẹt ở mọi sân, khối chặn khớp với hình.
- Khán Giả ngồi có khớp ghế trong nhà hát không.
- Mọi con số, vì chưa có trận đánh nào.
