# Map 2: Rừng Tro Tàn, mặt bằng

**Đã duyệt ngày 2026-12-28, chọn A cả ba chỗ.** Khối thô đã duyệt. Đã vẽ chi tiết đợt 1: cây khổng lồ, ba rễ, rừng ba vùng. Cỡ 3.600 stud như kế hoạch.

![Mặt bằng Map 2](anh-map2/01-mat-bang.png)

## Ý chính
Một cây khổng lồ cháy dở đứng lệch về tây bắc. Ba rễ của nó uốn ra khắp map, cao 42 stud, lưng rộng 80 tới 126 stud, chạy và đánh nhau được ở trên.

- **Trên lưng rễ:** đường nhanh, thoáng, nhìn xa, nhưng quạ dễ thấy mình.
- **Dưới rừng:** kín, nhiều đồ, nhiều quái rình.
- **Đổi tầng:** mỗi rễ có 4 dốc bên và 1 dốc ở ngọn. Có 5 chỗ rễ gãy: người đi trên qua cầu thân cây, người đi dưới chui qua.

## Khác Map 1 ở đâu
| | Map 1 | Map 2 |
|---|---|---|
| Hình từ trên cao | Thành có tường bao ở giữa | Ba rễ uốn xoáy, không có tường |
| Mốc lớn | Tháp đá ở chính giữa | Cây cháy, lệch tây bắc |
| Màu | Xám đá, cờ đỏ | Ba vùng: tro xám, rêu xanh, than cháy |
| Đi lại | Phố và cổng | Hai tầng đường: lưng rễ và dưới rừng |

## 12 khu
| # | Khu | Có gì | Độ khó |
|---|---|---|---|
| 1 | Gốc Cổ Thụ | Hốc cây rỗng đi xuyên được, bàn bản đồ, rương tốt nhất, thang lên chảng ba | Khó |
| 2 | Rừng Sừng | Cây cháy như sừng, có bãi trống để dụ Nai Sọ đâm vào cây | Vừa |
| 3 | Đỉnh Sọ Nai | Sọ nai đá trên gò cao 60, leo lên ngắm cảnh | Vừa |
| 4 | Tổ Quạ | Cây cúi đầu treo đầy tổ, sàn gỗ cao 90 | Vừa |
| 5 | Làng Lò Than | Nhà vỏ cây, lò rèn, Thợ Đốt Than | Vừa |
| 6 | Nhà Cưa Bên Hồ | Nhà cưa, cần trục, Mụ Phù Thủy Tro | Khó |
| 7 | Vòng Rễ Trời | Rễ cong thành cổng vòm lớn, chỗ cho một boss mượn | Vừa |
| 8 | Vườn Tượng Than | Người hóa than quỳ quanh giếng cạn | Dễ |
| 9 | Hang Sói Khe Than | Lòng khe sâu 45, than còn đỏ, Sói Đầu Đàn Ba Sẹo | Khó |
| 10 | Lò Đôi Khổng Lồ | Hai lò than cao như tháp, leo lên miệng lò được | Vừa |
| 11 | Trại Săn Bỏ Hoang | Lều da rách, cũi sắt, Chó Tro | Dễ |
| 12 | Bãi Cây Đổ | Thân cây chồng chéo, Gốc Cây Rình, Lợn Than | Khó |

Ngoài ra có 6 sân boss đêm, 40 trại, 7 nhà nguyện, 30 chỗ nhỏ có tên, 6 điểm xuất phát, 4 chỗ ngắm cảnh. Rương, trụ chuông và lái buôn sẽ xếp sau khi mặt bằng được duyệt.

**6 phòng ẩn:** bụng Rễ Nam, hàm Sọ Nai, buồng dưới hốc cây, lò thứ ba bị lấp, hang sau vách nứt Khe Than, kho dưới sàn nhà cưa.

## Ba chỗ đã chọn (A hết)
1. **Cây đứng đâu?**
   - **A (đề xuất):** lệch tây bắc như ảnh. Khác hẳn Map 1, đứng góc nào cũng đoán được hướng.
   - B: giữa map. Đi khu nào cũng gần cây, nhưng giống cách xếp của Map 1.
2. **Vùng đông nam màu gì?**
   - **A (đề xuất):** còn rừng rêu xanh, là phần rừng chưa cháy tới. Ba vùng nhìn là phân biệt được ngay.
   - B: cháy hết cả map. U ám hơn, nhưng ba vùng dễ giống nhau.
3. **Khi tro rơi thì sao?** Luật đã có trong kế hoạch là tro rơi che tầm nhìn.
   - **A (đề xuất):** chỉ mù dưới rừng, trên lưng rễ vẫn thấy xa nhưng quạ kéo tới. Người chơi phải chọn đường.
   - B: mù đều cả map. Đơn giản hơn cho bên code.

## Đã kiểm trên giấy
Chạy `node tools/map2/mat-bang.mjs`, kết quả đạt:
- Đi bộ tới được mọi khu, trại, sân boss từ điểm xuất phát.
- Sáu sân boss phẳng, trống trong bán kính 150; bãi trại bán kính 34, bãi boss nhỏ 45.
- Quãng đường dài nhất không có gì trong tầm 130 stud là 450 stud; mức cho phép là 560, tương đương 20 giây chạy.
- Chỗ xa mọi thứ nhất là 244 stud.

Chưa kiểm được trên giấy: cảm giác đánh trên lưng rễ, độ nặng trên điện thoại của rừng nhiều cây. Hai việc này thử ở bước khối thô, trước khi vẽ chi tiết.

## Khối thô
![Khối thô Map 2](anh-map2/02-khoi-tho.jpg)

    rojo build tools/map2/xem.project.json -o XemMap2.rbxlx
    node tools/map2/dung.mjs XemMap2 troi,dat,khoi,co-thu,re,rung,kiem-vat,kiem

Chạy đúng thứ tự. `dat` xóa sạch Terrain. Đặt `LUU=1` ở trước để lưu file.

- `kiem` dò bằng khối thật, dốc tối đa 45 độ, tính cả hai tầng: 256/256 mục đạt (khu, trại, sân, dốc, cầu, chỗ chui, chỗ ngắm cảnh).
- `chay-thu.mjs` thả người máy chạy tốc độ 28 trên mọi con đường: 189/189 đoạn đi thông.
- Độ nặng lúc chơi trên máy tính, sáu góc: 62 tới 88 nghìn tam giác, 235 tới 412 lượt vẽ. Đây mới là khối thô, vẽ chi tiết sẽ nặng thêm nhiều.
- Tán rừng rêu nằm dưới mức lưng rễ (42) để đứng trên rễ nhìn được xa.
- Sọ nai dời sang phía tây gò vì chỗ cũ nằm trên đường.

Chưa có: tro rơi, 6 phòng ẩn, rương, trụ chuông, lái buôn. Chưa thử đánh nhau trên lưng rễ, chưa thử điện thoại.

## Chi tiết đợt 1 (28/12/2026)
![Chi tiết đợt 1](anh-map2/03-chi-tiet-dot-1.jpg)

| Phần | Có gì |
|---|---|
| `co-thu` | 24 thớ vỏ xoắn, ba cửa hốc hình vòm nhọn thông nhau, bàn bản đồ, lối ván lên chảng ba, cành gãy, khe than đỏ |
| `re` | Thớ rễ bó hai bên, mảnh vỏ và gốc cành trên lưng, dốc bên, dốc ngọn, năm cầu thân cây. Gò gốc cũng nằm ở đây |
| `rung` | 3.759 cây (15 kiểu), 7.331 cỏ, đá, gốc cụt, than vụn |
| `ve-chung` | Đồ nghề chung, các phần nạp bằng `--@nap` |

- Đi bộ tới được 256/256 mục, người máy đi thông 189/189 đoạn.
- `kiem-vat` tìm vật nhìn đặc mà đi xuyên được: 6.888 vật ngang tầm người, còn 4. Ba tảng đá nằm trên núi không tới được, một thớ rễ nhỏ ở chân lối lên chảng ba.
- Độ nặng lúc chơi trên máy tính, 11 góc: 123 tới 322 nghìn tam giác, 280 tới 588 lượt vẽ. Nặng nhất là rừng rêu đông nam. Mức Map 1 là 515 và 606.
- Màu cam dưới đất chỉ dành cho báo đòn, nên không đặt khe than trên mặt lưng rễ.
- Vỏ cây dùng Basalt và Rock. Đừng dùng Cobblestone: nhìn gần thành đá lát.

Số liệu trong mục "Khối thô" ở trên là của bản trước.

## Chi tiết đợt 2 (28/12/2026)
![Chi tiết đợt 2](anh-map2/04-chi-tiet-dot-2.jpg)

Dựng lại từ đầu, chạy đúng thứ tự:

    node tools/map2/dung.mjs XemMap2 troi,dat,khoi,co-thu,re,khu,diem,phong-an
    node tools/map2/ghi-moc.mjs
    node tools/map2/dung.mjs XemMap2 rung,thoi-tiet,kiem-vat,kiem

| Phần | Có gì |
|---|---|
| `khu` | Mười một khu lớn và bốn cầu gỗ thấp |
| `diem` | 6 sân boss, 5 bãi boss nhỏ, 40 trại, 7 nhà nguyện, 6 cổng xuất phát, 30 chỗ nhỏ |
| `phong-an` | 6 phòng ẩn. Bốn phòng đục vào đất, nên chạy lại `dat` thì phải chạy lại phần này |
| `moc` | Hình 16 trụ chuông, 5 xe lái buôn, đồ quanh 54 chỗ rương. `ghi-moc.mjs` chạy phần này rồi ghi `moc.json` |
| `thoi-tiet` | Script tro rơi trên máy người chơi |
| `khuon-do`, `tim` | Khuôn đồ vật và hàm tìm chỗ trống, nạp bằng `--@nap` |

**Cho bên code**
- Rương, chuông, lái buôn: đọc `tools/map2/moc.json`, cùng dạng với mảng `diem` của Map 1. Map không dựng rương. **Số lượng, vị trí và bậc rương là số tạm, chờ duyệt** (lấy theo số của Map 1).
- Phòng ẩn dùng đúng thẻ của Map 1: `PhongAn_TuongGia` (6), `PhongAn_Ruong` (7), `PhongAn_Quai` (4).
- Tro: `workspace:SetAttribute("Tro", 0 đến 1)`; tắt riêng phần mù bằng `TroMu = false`. Đứng thấp thì mù thêm, lên lưng rễ trở lên thì trời quang. Script này chỉ đổi hình, chưa có luật quái nhìn gần hơn.

| Phòng ẩn | Cách vào | Rương |
|---|---|---|
| Bụng Rễ Nam | vỏ cây giả ở sườn tây rễ | bậc 3 |
| Hàm Sọ Nai | tường đá sau gáy sọ | bậc 3 |
| Dưới hốc cây | hố bậc cạnh bàn bản đồ, tường giả ở đáy | bậc 3 |
| Lò thứ ba bị lấp | gạch chèn ở chân lò thấp | bậc 2 |
| Hang Khe Than | vách nứt phía tây khe | bậc 2 và 1 |
| Kho dưới nhà cưa | khoang hở trên sàn, tường giả ở đáy | bậc 2 |

**Kết quả kiểm trên bản cuối**
- `kiem`: 348/348 mục đi tới được, đã tính thêm 92 mốc rương, chuông, lái buôn.
- Người máy: 189/189 đoạn thông. `chay-an.luau`: 6/6 tường giả chặn được, phá xong thì tới được rương.
- `kiem-vat`: 7.462 vật ngang tầm người, còn 20 đi xuyên được, đều là đá nhỏ, đống than, nấm hoặc nằm trên núi. Khuôn rỗng ruột (nhà, cổng, vòm) được bỏ qua trong bài này.
- Độ nặng lúc chơi trên máy tính, 12 góc: 208 tới 538 nghìn tam giác, 344 tới 478 lượt vẽ. Map 1 là 515 và 606. Nặng nhất là rừng rêu đông nam khi đi từ khu khác tới; vào thẳng chỗ đó thì 262 nghìn.
- Lỗi cũ đã sửa: lối xoắn lên Tổ Quạ chui dưới gầm sàn nên không lên được. Bài `kiem` trước đây quá lỏng nên không thấy.

Chưa thử: điện thoại, nhiều người chơi, đánh nhau thật. Bản nhẹ và tiếng: xem mục dưới.

## Bản nhẹ, tiếng, file giao (28/12/2026)

**Bản nhẹ (`xa-gan`).** Đồ nhỏ, đèn, khói ở xa thì ẩn; đồ chặn người không bị đụng tới. Máy cảm ứng cắt gần hơn và bớt bóng đổ. So sánh: `workspace:SetAttribute("XaGan", false)`. Thử bản điện thoại trên máy tính: `SetAttribute("XaGanNhe", true)` trước khi vào chơi.

Nghìn tam giác/lượt vẽ, đo lúc chơi trên máy tính, có tro rơi. Bản điện thoại đo với tầm bóng 70, sau đó nới lên 115 cho bóng khỏi mất sớm nên số thật nhỉnh hơn một chút:

| Góc | Chưa làm nhẹ | Máy tính | Điện thoại |
|---|---|---|---|
| Rừng rêu đông nam | 536/478 | 489/447 | 481/442 |
| Vòng Rễ Trời | 416/388 | 401/377 | 398/377 |
| Sân thân rỗng | 369/412 | 352/402 | 340/399 |
| Làng Lò Than | 323/376 | 303/374 | 294/370 |
| Đỉnh sọ | 306/448 | chưa đo | 232/401 |
| Trại săn | 297/378 | 273/371 | 262/371 |
| Nhà cưa | 286/310 | 273/306 | 265/306 |
| Rừng Sừng | 278/351 | 251/340 | chưa đo |
| Sàn Tổ Quạ | 275/447 | chưa đo | 233/398 |
| Đầu cầu Rễ Nam | 252/420 | chưa đo | 234/386 |
| Lò đôi | 220/354 | 214/348 | 204/344 |
| Khe Than | 209/344 | 190/342 | 171/340 |

Mọi góc dưới mức 720/585. Đây là bật tay chế độ nhẹ trên máy tính, chưa giả lập máy yếu và chưa thử điện thoại thật.

**Tiếng (`tieng`).** Script `TiengMap`: gió hú (lên cao to dần, vào nhà thì đục), lửa ở bếp trại và lò, gỗ rền, quạ kêu. Tiếng của Pro Sound Effects trên Creator Store, tự vào nhóm âm lượng `Tieng` nếu game có. Tắt: `workspace:SetAttribute("TiengMap", false)`. Mới kiểm là tiếng có phát, chưa ai nghe để chỉnh to nhỏ.

**File giao cho bên code**

| File | Là gì |
|---|---|
| `art/Map2_Canh.rbxm` | Thư mục `Map2`: mọi khối, phòng ẩn, thẻ (6,2 MB) |
| `art/Map2_Dat.rbxm` | `Terrain` (3,4 MB) |
| `art/Map2_ThoiTiet.rbxm`, `Map2_XaGan.rbxm`, `Map2_Tieng.rbxm` | Ba LocalScript, đặt vào `StarterPlayerScripts` |
| `tools/map2/map2.project.json` | Mẫu Rojo, có sẵn ánh sáng và Streaming |

- Xem riêng map: `rojo build tools/map2/map2.project.json -o tmp/Map2.rbxl`.
- Ba script này trùng tên với script của Map 1. Đổi map trong cùng một place thì chỉ bật bộ của map đang chơi.
- Cách ghép vào game, mốc cho code, cách xuất lại: `docs/ban-giao-map2.md`. Dựng từ đầu thì thêm `xa-gan,tieng` vào cuối lệnh dựng.
- Còn một `SpawnLocation` để đi thử; game tự đặt chỗ sinh thì xóa nó.

## Soát lại Map 2 (28/12/2026)
Siết bài kiểm trước, chạy trên map cũ để bắt lỗi, rồi mới sửa. Kết quả: `kiem` 1.147/1.147, người máy 199/199 đoạn mỗi chiều, phòng ẩn 6/6. Các số 348/348 và 189/189 ở trên là của bài cũ, không dùng nữa.

| Lỗi | Đã sửa |
|---|---|
| Lối xoắn Sọ Nai hụt gần 12 stud | Thêm sàn nối vào đỉnh sọ |
| Ván chảng ba chui gầm sàn, cụng đầu, không lên được | Lối ván dừng đúng mép sàn |
| Kho dưới nhà cưa không có đáy, người rơi khỏi map | Đổ thêm đất rồi mới đục hầm |
| Hốc Sọ Nai: nhảy lên đá rồi chui lọt từ nóc | Bịt kín nóc, hai bên, lưng |
| Vỏ Cổ Thụ thủng ở hướng tây nam | Phần dọn chỗ dừng trong lòng cây |
| Tường giả Bụng Rễ Nam trồi ra ngoài rễ | Lùi vào sườn rễ |
| Chân vòm rễ đứng ngay giữa bãi boss Vòng Rễ | Xoay ba vòm 30 độ |
| Cửa lò thứ ba quay ngược | Quay vào giữa khu |
| Mù theo camera, ghi đè `Atmosphere` | Theo độ cao nhân vật, dùng lớp màu `TroMau` riêng |
| Mốc lái buôn trong khối chặn xe; một trụ chuông trên bờ dốc | Dời ra trước xe; chọn chỗ bằng |
| Ba trại tên tạm | Trại Tuyết Tro, Trại Còi Xương, Trại Da Nai |

Đường leo xuống từ miệng hai lò phải nhảy qua gờ cao 4 stud. Độ nặng đo lại tám góc: cao nhất 485 nghìn tam giác, 441 lượt vẽ (rừng rêu đông nam).

Sau đó dựng thêm nét riêng (`net-rieng`), kiểm lại: `kiem` 1.569/1.569, người máy 211/211 đoạn mỗi chiều, phòng ẩn 6/6. Lúc này lộ thêm kẽ hai bên tường giả kho nhà cưa, đã đóng vách gỗ bịt. Mười hai góc đo nặng nhất vẫn là rừng rêu đông nam: 491 nghìn tam giác, 449 lượt vẽ.

Thứ tự dựng mới: `troi,dat,khoi,co-thu,re,khu,diem,phong-an,net-rieng`, rồi `ghi-moc.mjs`, rồi `rung,thoi-tiet,xa-gan,tieng,kiem-vat,kiem`. Muốn chạy lại riêng `net-rieng` thì chạy `re,phong-an` trước, vì nó bỏ vài thớ rễ ở chỗ lối tắt.

`phong-an` đổ thêm đất dưới nhà cưa, nên vẫn chạy sau `dat` như cũ. Muốn soi chỗ kẹt thì đặt `SOI` ở đầu `kiem.luau`.

## Tường viền (30/12/2026)
Phần `vien` dựng 48 tường tàng hình theo chân núi, chạy lúc nào cũng được, sau `dat`. Trước đó leo được lên lưng núi ở đông bắc và phía tây rồi ra khỏi map.

Quét lớn sau mỗi lần sửa map: `node tools/map2/dung.mjs XemMap2 kiem-chat` (6 giây, chỉ đọc, gồm cả `kiem`). Sửa chính bài kiểm thì chạy `thu-kiem-chat`: nó cài sáu lỗi tạm và phải bắt đủ sáu.

Số liệu: `tools/map2/bo-cuc.json` (do `mat-bang.mjs` sinh ra, đừng sửa tay).
