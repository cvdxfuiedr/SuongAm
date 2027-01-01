# Map 5 "Kinh Thành Cát Vùi": trang ý tưởng

Ngày 2027-01-01. **Bước 1, chờ sếp duyệt.** Sếp đã chọn ý sa mạc cát vùi; trang này chờ duyệt bố cục và luật. Chưa có mặt bằng, chưa dựng gì. Ý cũ Mỏ Đáy Lửa để dành cho [Map 7](map7-y-tuong.md).

![Sơ đồ hướng A nhìn từ trên, và hai hướng còn lại](anh-map5/so-do.png)

## Nét riêng
**Mỗi đêm bão cát đổi map: phường hôm nay vào được thì mai nằm dưới cát, phường mai trồi lên thì hôm nay chỉ thấy vài nóc nhà.** Người chơi luôn phải nghĩ: "chỗ này đêm nay mất, vào trước hay thôi?"

**Nhìn là nhớ:** tượng vua khổng lồ chìm nửa người giữa sa mạc, một tay giơ khỏi cát. Đứng đâu cũng thấy. Màu vàng cát và xanh ngọc.

**Cảnh nhớ nhất, "Sáng Hôm Sau":** hạ boss đêm 1 xong, bão tan. Nơi hôm qua là bãi cát trống giờ là cả một phường nhà cột xanh ngọc, còn phường mình vừa đánh hôm qua chỉ còn nóc.

Khác bốn map trước: Map 1 công thành, Map 2 săn trong rừng, Map 3 canh giờ nước, Map 4 hai bờ soi nhau. Gần Map 3 nhất, nhưng nước lên xuống ngay giữa ngày và phải chạy, còn cát chỉ đổi ban đêm nên **không đuổi ai bao giờ**.

## Ba hướng bố cục
| | A. Bốn Phường Quanh Vua (khuyên) | B. Dòng Sông Chết | C. Kinh Thành Liền Khối |
|---|---|---|---|
| Một câu | Tượng vua ở giữa, bốn phường bốn góc, mỗi ngày lộ hai | Sông khô cắt ngang map, cồn cát lấn từ tây sang đông | Một thành phố lớn, sáu phường sát nhau, mỗi ngày lộ ba |
| Mỗi trận một khác | 6 cách bốc cặp phường | Ít: luôn đi một chiều | 20 cách |
| Dễ hiểu | Dễ, bốn góc bốn tên | Dễ nhất | Khó, các phường trông liền nhau |
| Chống trống | Phải rải thêm chỗ nhỏ | Hai rìa xa sông dễ trống | Trong thành dày, ngoài thành trống |
| Chỗ đánh | Rộng, sân boss nằm hẳn ngoài phường | Rộng | Chật |
| Độ nặng | Vừa: lúc nào cũng chỉ hai phường lộ | Nhẹ nhất | Nặng nhất |
| Rủi ro chính | Bốn phường giống nhau | Chơi vài trận thành lối mòn | Giống Map 1 |

**Vì sao khuyên A.** Trận nào cả đội cũng được thấy đủ bốn phường, không phường nào phí công vẽ. Bốn phường cho số đồ bằng nhau nên bốc cặp nào cũng công bằng. Sân boss nằm ngoài phường nên bão không đụng tới.

## Luật Cát Vùi
### Mấy trạng thái
- Đầu trận bốc **hai phường lộ** trong bốn. Ngày 2 đổi hết: hai phường đó vùi, hai phường kia lộ. Cả trận cát chỉ đổi **một lần**.
- **Phường lộ:** lòng phường thấp hơn mặt cát khoảng 24 stud, có phố, nhà, quái khó và đồ tốt. Xuống bằng dốc ở cả bốn phía.
- **Phường vùi:** cát đầy tới mái. Vẫn chạy, đánh được ở trên, có hai trại và một rương giữa các nóc nhà. Không thành vùng cấm.
- Trận ngắn một ngày thì không đổi cát.

### Báo trước
| Lúc | Người chơi thấy |
|---|---|
| Đầu ngày 1 | Bản đồ vẽ sẵn: phường lộ màu ngọc kèm chữ "đêm nay vùi", phường vùi màu cát kèm chữ "mai lộ" |
| Giây 630, lúc hiện sân boss | Tù và vang, gió nổi, cát bay về phía hai phường sắp vùi |
| Trong trận boss đêm 1 | Bão vòng quanh ngoài sân, trong sân vẫn trong |
| Sáng ngày 2 | Bão tan, máy quay lia qua hai phường mới, bản đồ đổi màu |

### Ai đang đứng ở đó thì sao
- **Người: không có ai.** Đêm xuống game vốn đưa cả đội vào sân boss. Cát đổi đúng lúc đó, nên không ai bị chôn, không cần luật đẩy người.
- **Quái và boss nhỏ:** cất đi cùng phường. Chưa hạ thì coi như lỡ.
- **Rương chưa mở:** vùi theo phường. Đây là cái giá của việc chọn.
- **Túi Đốm Sáng của người chết:** được nâng lên mặt cát, **không bao giờ mất vì bão**.
- **Đường chính, lò rèn, lái buôn, trụ chuông:** đặt ngoài phường, không bao giờ vùi.

### Đổi đất giữa trận có làm được không
**Có khả năng, nhưng chưa thử.** Trong `src/` chưa có chỗ nào sửa đất lúc đang chơi, nên phải dựng thử trước khi vẽ. Hai cách:

| | Cách 1: ghi Terrain đã lưu sẵn (thử trước) | Cách 2: nắp cát bằng khối, hiện và cất |
|---|---|---|
| Được | Cát thật, hình và khối chặn là một. Chỗ sống lại và quái tự hiểu | Nhanh, code đã có kiểu cất Model của map (`CoQuan.luau:207`) |
| Lo | Máy chủ giật, máy yếu chưa kịp tải | Lộ mép nối. Chỗ sống lại chỉ nhìn Terrain (`DatDung.luau:54`) nên có thể thả người **dưới** nắp nếu nắp không đặc |

Một phường khoảng 300 nghìn ô đất, bốn phường 1,2 triệu. Giới hạn một lần ghi của Roblox là khoảng 4,2 triệu ô. Chia nhỏ, ghi rải trong 60 giây lúc cả đội đánh boss ở cách phường từ 260 stud. Ghi chưa xong thì sáng đến chậm vài giây.

**Phải đạt ở khối thô mới đi tiếp:** máy chủ không khựng quá 0,1 giây mỗi lần ghi, máy yếu thấy đủ đất trước khi người chạy tới, mười trận liền bộ nhớ không phình. Không đạt thì sang cách 2.

## 12 khu
| Khu | Khi nào | Độ khó | Nét chính |
|---|---|---|---|
| **Phường Thợ Vàng** | theo bão | khó | Lò vàng, kho, sân đúc mặt nạ |
| **Phường Vũ Nữ** | theo bão | khó | Sân múa bậc tròn, rèm đá, hồ cạn |
| **Phường Lăng Mộ** | theo bão | khó | Phố mộ, cửa đá trượt, bia cao |
| **Phường Kênh Ngọc** | theo bão | khó | Kênh khô lát gạch ngọc, cầu thấp |
| **Vua Nửa Người** | luôn có | rất khó | Leo lên cánh tay và vai tượng, rương tốt, bàn bản đồ |
| **Vách Mộ Đá** | luôn có | khó | Mặt tiền đục trong vách, hầm mộ |
| **Ốc Đảo Ngọc** | luôn có | dễ | Cây cọ, lái buôn. Nước chỉ tới mắt cá, lội qua được |
| **Chợ Lữ Hành** | luôn có | dễ | Lều, xe, lò rèn |
| **Bãi Xương Khổng Lồ** | luôn có | vừa | Xương sườn cao như cột, chạy xuyên qua được |
| **Chiến Trường Ma** | luôn có | vừa | Cờ gãy, khiên cắm cát. Chỗ của sự kiện |
| **Giếng Bậc** | luôn có | vừa | Giếng vuông xuống từng bậc thoải |
| **Hàng Cột Nghìn Bước** | luôn có | vừa | Đường rước vua, cột hai bên, đánh giữa đường |

**Bốn phường phải khác dáng khi nhìn xa:** ống khói lò, vòm tròn góc cạnh, bia nhọn, cầu dài. Kiểm bằng ảnh đặt cạnh nhau trước khi vẽ chi tiết.

### Chống trống
- Luật: đứng đâu cũng cách chỗ đáng ghé **không quá 12 giây chạy** (khoảng 300 stud đường thẳng). Lòng sân boss là ngoại lệ, cố ý để trống.
- Đo trên bản phác: nếu chỉ có trại và khu thì chỗ xa nhất là 29 giây, không đạt. Thêm khoảng 35 tới 40 **chỗ nhỏ** (giếng, cột gãy, lều rách, xe lật) thì đạt ở cả sáu cặp phường; nửa map cách dưới 6 giây.
- Chỗ nhỏ dùng lại khoảng tám khuôn. Mỗi chỗ có một thứ: bình đập được, đồ dùng lẻ hoặc dấu chỉ đường.
- Cồn cát thấp, không che tượng vua. Cát **không** làm chậm, không có cát lún.

## Quái: 1 có sẵn, 8 mới
| Con | Cách đánh | Kiểu đòn đã có |
|---|---|---|
| Xạ Thủ | Đang có | bắn thẳng |
| **Lính Đất Nung** | Đứng hàng như tượng, đòn nặng làm nứt vỏ | chém quạt, vỏ như lính khiên |
| **Kẻ Vùi Cát** | Nằm dưới gò cát lạ màu, lại gần thì chồm lên | quái rình |
| **Bọ Hung Xanh** | Nhỏ, đi bầy, sợ đòn quét | lao ngắn |
| **Kẻ Thổi Sừng** | Yếu, thổi thì cả trại kéo tới | thổi kèn báo động |
| **Người Quấn Vải** | Chậm, trâu, quét tay rộng | chém quạt |
| **Thợ Đào Trộm** | Ném vò dầu rồi lùi | vùng lửa |
| **Chó Rừng Mào Đỏ** | Đi đôi, con trước dụ, con sau vồ | lao |
| **Nữ Tế Cát** | Đứng xa, gọi vòng cát nổ dưới chân, báo trước | vòng nổ |

Bọ Hung Xanh và Kẻ Vùi Cát chỉ hiện khi có dấu báo, không bao giờ trồi lên trúng chân người.

## Boss
**Sáu boss nhỏ**, mỗi phường một con, hai con ngoài trời. Mỗi ngày gặp được bốn.

| Con | Ở đâu | Cách đánh |
|---|---|---|
| **Người Canh Kho Vàng** (mới) | Thợ Vàng | Giáp vàng chậm mà đau. Đánh gãy từng mảng giáp thì nhanh lên nhưng mỏng máu |
| **Hai Chị Em Múa Đao** (mới) | Vũ Nữ | Hai con luân phiên, dùng lại kiểu cặp của Cặp Thợ Lặn |
| Kẻ Nện Huyệt (có sẵn) | Lăng Mộ | Búa nện sóng |
| **Bọ Cạp Ngọc** (mới) | Kênh Ngọc | Càng quét, đuôi chích theo vạch thẳng. Đuôi cắm đất là lúc hở |
| **Thầy Gọi Cát** (mới) | Vách Mộ Đá | Bắn chùm có khe lách, vòng cát nổ |
| **Tướng Cờ Gãy** (mới) | Chiến Trường Ma | Giáo lao thẳng, cắm cờ thành vùng phải tránh |

- **Boss đêm 1:** lấy trong danh sách chung đang có.
- **Boss đêm 2: Bọ Hung Khiêng Trời** (mới). Bọ khổng lồ đẩy quả cầu đá khắc mặt trời. Lăn cầu theo vạch thẳng, chui xuống cát rồi trồi lên trong vòng báo, nện sóng tròn. Đánh gãy thế đúng lúc nó tựa vào cầu thì cầu lăn đè chính nó. Kiểu đòn đã có: vạch lao, biến mất rồi bổ, sóng tròn.
- **Trùm: Vị Vua Không Được Chôn** (mới). Chính là ông vua của bức tượng, đeo mặt nạ đôi:
  - *Mặt Vàng:* áp sát, chém quạt rộng, vệt nắng.
  - *Mặt Ngọc:* lùi xa, bắn tia, vòng cát nổ.
  - Mặt đổi kèm tiếng chuông và đổi màu cả sân, nên lúc nào cũng biết phải lại gần hay tản ra. Nửa máu thì mặt nạ nứt, đòn gần nối thẳng sang đòn xa.
  - Kiểu đòn đã có: chém quạt, tia, vòng nổ, sóng tròn, tiếng vọng của Vua Trong Sương.

## Cơ quan, phòng ẩn, sự kiện
- **Cửa đá trượt** (cần gạt), **cửa lối tắt**, **tường nứt**, **đèn trụ**, **bàn đạp bắn tên** ở Lăng Mộ, **kẻ báo động**. Đều là món code đã có.
- **Gương nắng** (mới, để sau nếu thiếu giờ): đẩy khiên đồng cho tia nắng tới mắt cửa.
- **Sáu phòng ẩn:** mỗi phường một, một trong Vách Mộ Đá, một sau vai tượng vua. Phòng trong phường chỉ vào được lúc phường lộ.

**Ba sự kiện**, mỗi trận tối đa một như đang chạy:
1. **Trận Đánh Ma** (nét riêng). Hai đạo quân ma, Cờ Vàng và Cờ Ngọc, đứng giữa Chiến Trường. Gõ trống phe nào thì đánh **ba đợt quân phe kia**, giữ trống 60 giây.
   - Quái hiện nay không biết đánh nhau. Nên lính ma phe mình chỉ là hình múa ở vòng ngoài, việc đánh là của người chơi. Làm vậy không cần luật đồng minh.
   - Thưởng hai phe ngang giá, khác loại. Chi tiết ở mục Cân bằng.
2. **Đoàn Lữ Hành Không Người:** đoàn xe đi dọc đường cột, chặn được thì có rương. Dùng lại luật đoàn xe tang.
3. **Kẻ Săn:** dùng lại nguyên.

## Đồ
- **Vũ khí Quạt Sắt:** hai quạt thép. Đòn nhẹ nhanh, đòn nặng quạt gió đẩy quái thường lùi ra. Khác Giáo Móc của Map 7 là kéo lại.
- **Đồ dùng:** **Vò Bọ Hung** (ném ra, quái thường bị bọ quấy, khựng vài giây), **Bình Nước Mát** (cả đội đứng gần hồi thể lực nhanh 10 giây).
- **Bùa:** **Nửa Mặt Nạ** (đầy máu thì đánh mạnh thêm), **Cát Trong Tay** (né sát đòn thì đòn kế mạnh thêm).
- **Đồ rơi:** Lính Đất Nung hay rơi đá mài, Người Quấn Vải rơi Dầu Đèn, Thợ Đào Trộm rơi chìa.

## Ba kiểu trời, mỗi trận bốc một
| Kiểu | Nhìn thấy | Đổi gì |
|---|---|---|
| **Nắng Trắng** | Trời xanh nhạt, bóng đổ sắc, thấy rất xa | Trại có thêm Xạ Thủ |
| **Bụi Vàng** | Bụi vàng bay ngang, chân trời mờ | Quái nhìn kém hơn, dễ lén. Nhiều Kẻ Vùi Cát hơn |
| **Mưa Hiếm** | Mây tím, mưa to, cát sẫm màu, hoa nở ở Ốc Đảo | Bọ Hung Xanh ra nhiều, kéo theo nhiều Đốm Sáng |

Không kiểu nào che quái và dấu báo đòn trong tầm đánh. Nắng không làm mất máu.

## Cân bằng
**Trả lời thẳng: trên giấy và trên máy tính thì cân, chưa ai chơi thử.** Mọi số dưới đây là **số đề xuất**.

### So với Map 1 tới 4
| | Map 1 | Map 2 | Map 3 | Map 4 | Map 5 mỗi ngày | Map 5 cả trận |
|---|---|---|---|---|---|---|
| Trại | 37 | 40 | 48 | 48 | **44** | 62 |
| Rương | 64 | 54 | 63 | chưa ghi | **58** | 86 |
| Rương bậc 1 / 2 / 3 | 24 / 30 / 10 | 34 / 14 / 6 | 38 / 21 / 4 | chưa ghi | **30 / 22 / 6** | 40 / 36 / 10 |
| Boss nhỏ | 6 | 6 | 5 | 5 | **4** | 6 |

Map 1 tới 3 đếm từ mốc trong code, Map 4 theo trang ý tưởng và mặt bằng, chưa kể rương trong phòng ẩn. Map 5 dùng đúng bảng tỉ lệ rơi đồ chung, không đồ nào mạnh hơn map khác. Số cả trận lớn hơn không làm đội giàu hơn, vì một ngày chỉ kịp ghé khoảng 16 chỗ.

### Ai đi đường nào cũng đủ đồ đánh boss đêm?
Em lấy bài mô phỏng có sẵn của game, giữ nguyên luật đồ, cấp, máu quái, chỉ thay vị trí bằng bản phác Map 5. 720 trận mỗi ô. Số là **sát thương lệch bao nhiêu so với mức boss đang được cân**; bài kiểm của game cho phép lệch tới 12 %.

| Lối chơi | Đội | Đêm 1 | Đêm 2 | Trùm |
|---|---|---|---|---|
| Gặp đâu ghé đó | 1 người | +4 % | -1 % | -3 % |
| | 3 người | +6 % | +2 % | -1 % |
| Săn phường lộ | 1 người | +7 % | +2 % | -1 % |
| | 3 người | +9 % | +4 % | 0 % |
| Né hẳn phường | 1 người | -4 % | **-11 %** | -7 % |
| | 3 người | -1 % | -7 % | -6 % |

- **Bốc cặp phường nào cũng như nhau:** sáu cặp chênh nhau nhiều nhất 4 điểm phần trăm.
- **Vào phường có lời, nhưng không bắt buộc.** Lời chừng 6 tới 13 điểm so với né hẳn. Phường khó hơn nên lời là đúng.
- **Cao nhất:** đội hai người săn phường vào đêm 1 mạnh hơn 10 %, vẫn trong mức cho phép.
- **Chỗ mong manh nhất:** một mình mà né hẳn phường thì vào đêm 2 yếu hơn 11 %, sát mức cho phép. Cách chỉnh: thêm một chỗ bậc 2 gần mỗi điểm xuất phát, thử lại cho còn dưới 8 %.
- **Nếu săn phường lời quá:** bớt một rương bậc 3 mỗi phường trước, đừng giảm đồ ngoài trời.

**Bài này chưa tính:** vòng sương, quái và boss riêng của Map 5, sự kiện, đường phố trong phường. Nó trả lời "đủ đồ không", chưa trả lời "thắng được không".

### Trận Đánh Ma: không phe nào lời hẳn
| | Cờ Vàng | Cờ Ngọc |
|---|---|---|
| Quân phải đánh | 3 đợt | 3 đợt, tổng máu lệch dưới 5 % |
| Phần chung, mỗi người | 200 Đốm Sáng, 1 đá mài | y hệt |
| Phần riêng | Chọn 1 trong 3 **vũ khí** bậc 3 | Chọn 1 trong 3 **bùa** bậc 3 |

- Trống mỗi phe treo sẵn hình món thưởng, biết trước khi chọn.
- Phe nào cho vũ khí, phe nào cho bùa **đổi theo trận**, để không có câu "cứ theo Cờ Vàng".
- Số đợt và số quân theo số người: 1, 2, 3 con mỗi đợt cộng một con to ở đợt cuối.
- Bỏ qua sự kiện vẫn đủ đồ: bảng trên không tính sự kiện.
- **Ngưỡng chỉnh:** ghi lại phe được chọn khi chơi thử. Một phe quá 60 % sau 30 lượt thì giảm món phe đó một bậc.

### Kẻ mạnh, kẻ yếu, và đồ bốc may rủi
- Cấp vẫn khóa bậc đồ cầm được ở cấp 1, 3, 6, 10 (`LevelLogic.luau:7`), nên lao vào phường từ giây đầu không biến ai thành quá mạnh.
- Trại trong phường có hai trại bậc 1 ở sát dốc, để người yếu vẫn vào được mép phường.

### Sẽ kiểm thế nào
1. **Bước 2, mặt bằng:** chạy lại `tools/map5/can-bang.mjs` với vị trí thật. Cả ba lối chơi, đội 1 tới 3 người, lệch không quá 12 %.
2. **Boss mới:** viết bài tỉ lệ thắng theo khuôn `tests/boss-*.spec.luau` đang có cho boss đêm và trùm, cho 1, 2, 3 người.
3. **Bước 4, khối thô:** chơi thật đủ hai ngày, mỗi lối chơi ít nhất một lượt. Ghi cấp, bậc đồ lúc vào đêm, rồi so với bảng trên.
4. **Chơi thử đông người:** ghi phe được chọn, số chỗ ghé, chỗ hay chết.

## Cần bên code đồng ý
Số dòng theo nhánh `map3-co-che` (1bf8f32), **không phải** `src/` trong nhánh này vì bản ở đây cũ hơn. Em chỉ đọc, không sửa.

**Đang có, dùng lại được**
| Việc | Ở đâu |
|---|---|
| Đêm đưa cả đội vào sân, có 12 giây bình minh | `src/shared/RunConfig.luau:30`, `:37` |
| Ẩn quái của trại đang bị ngập | `src/server/CanhGac.luau:341-355` |
| Không cho mở rương đang chìm | `src/server/Loot.luau:302` |
| Nâng túi của người chết lên | `src/server/Loot.luau:546` |
| Bốc kiểu theo trận, cùng số thì ra cùng kiểu | `src/shared/DamKieu.luau:17` |
| Lòng phường -24 và vách cao dưới 48 nằm trong giới hạn độ cao đang có | `src/server/DatDung.luau:10-11` |

**Việc phải xin**
| # | Việc | Vì sao | Cỡ |
|---|---|---|---|
| 1 | Khai báo Map 5 | Khung map dựng sẵn chỉ nhận map 2, 3 (`RunConfig.luau:5`); danh sách đất chưa có `Map5` (`MatDat.luau:5`); viền map (`DatDung.luau:6`) | Nhỏ |
| 2 | **Đổi cát trong đêm 1** | Chưa có chỗ nào sửa đất lúc chơi. Gọi ở lúc vào đêm (`Run.luau:407`), trả lại khi hết trận. Bên vẽ sẽ làm sẵn dữ liệu và bản chạy thử | Lớn |
| 3 | Trại, rương, boss nhỏ bật tắt theo phường và theo ngày | Luật ẩn đang chỉ bật cho Map 3 (`Nuoc.luau:17`) và theo mực nước, cần theo phường | Vừa |
| 4 | Bản đồ tô phường lộ, phường vùi, đổi sau đêm 1 | Nền bản đồ đang vẽ một lần lúc vào game (`BanDoView.luau:301-326`) | Vừa |
| 5 | Trận Đánh Ma | Sự kiện mới, mượn cách gọi đợt quân của chuông lớn (`CoQuan.luau:533`) | Vừa |
| 6 | Danh sách boss đêm 2 và trùm của map | `NightConfig.luau:12` | Nhỏ |
| 7 | Quái, boss, vũ khí, đồ mới | Như mọi map | Lớn |

**Nếu bên code từ chối việc số 2:** vẫn làm được map này. Mỗi trận bốc hai phường lộ và giữ nguyên cả trận, bày cát trước khi vào trận. Mất cảnh "Sáng Hôm Sau", còn lại giữ được gần hết.

## Rủi ro và cách tránh
| Rủi ro | Cách tránh |
|---|---|
| **Trống**, lỗi hay gặp của sa mạc | Luật 12 giây ở trên, máy đo lại ở mặt bằng và khối thô |
| **Nặng** vì thấy rất xa. Trần 720 nghìn tam giác, 585 lượt vẽ; mục tiêu 480 | Phường vùi thì cất phần nhà dưới cát, chỉ giữ mái. Nhà xa dùng bản đơn giản. Không dùng cỏ, bớt được món nặng nhất |
| **Đổi cát làm giật hoặc tải không kịp** | Thử đầu tiên ở khối thô, trước khi vẽ gì. Có cách 2 và phương án giữ nguyên cả trận |
| **Quái, rương, người kẹt trong cát** | Máy kiểm mọi mốc ở cả sáu cặp phường, cả hai ngày. Người máy chạy lại mọi đường sau khi đổi |
| **Xuyên vật thể** | Nhà mái bằng, tường dày, cột vuông hoặc tám cạnh: khối chặn là hộp, làm ngay lúc dựng khuôn. **Tránh:** rèm vải chắn lối, vòm cong, xương cong ngang tầm người. Xương sườn ghép từ đoạn thẳng |
| **Lạc đường** vì cát giống nhau | Tượng vua ở giữa. Mỗi góc một dáng phường. Đường lát đá và cột nối các khu |
| **Kẹt ở vành phường lộ** | Dốc thoải cả bốn phía, mỗi phía từ hai dốc rộng 24 stud. Rơi xuống là vào phố, không chết |
| **Vàng một màu, chán mắt** | Xanh ngọc trong phường, ba kiểu trời, cát đổi sắc theo giờ |
| **Người chơi tiếc đồ bị vùi** | Báo từ giây đầu, và trại trên mặt cát vẫn có đồ |

## Học từ đâu
**Em mới đọc bản tóm tắt của máy tìm kiếm, chưa mở bài gốc.** Ý kiến báo và người chơi lẻ, không phải khảo sát. Chỉ lấy ý, không lấy tên, hình hay bố cục.

| Nguồn | Người chơi nói | Mình làm |
|---|---|---|
| [Gamepressure](https://www.gamepressure.com/editorials/10-video-games-with-huge-maps-that-were-empty/zd47b), [PC Gamer](https://pcgamer.com/size-isnt-everything-in-open-world-games) | Chê map to mà không có gì để làm, trong đó có map hoang mạc | Luật 12 giây, chỗ nhỏ nào cũng có một thứ |
| [Wccftech](https://wccftech.com/review/elden-ring-nightreign-conquering-the-night/amp/) | Khen Nightreign khi địa hình đổi khác đi, chơi đỡ lặp | Cát đổi trong mọi trận |
| [OpenCritic](https://opencritic.com/news/18014/-thats-really-stupid-elden-ring-nightreign-players-want-a-way-to-manually-activate-shifting-earth) | Chê địa hình đổi quá hiếm và không tự chọn được | Trận nào cũng có, báo trước để tính đường |
| [Escapist](https://www.escapistmagazine.com/all-elden-ring-nightreign-shifting-earth-events/) | Thưởng giữa các vùng đổi không đều, có vùng bị coi là vô ích | Bốn phường cùng số đồ, đã thử bằng máy |
| [Tài liệu Terrain của Roblox](https://create.roblox.com/docs/reference/engine/classes/Terrain), [bài về rò bộ nhớ](https://devforum.roblox.com/t/terrainpasteregion-memory-leaks/2133522) | Có giới hạn ô mỗi lần ghi; có người báo một cách dán đất làm phình bộ nhớ | Ghi từng mảnh, thử mười trận liền |

## Sếp chọn giúp
| # | Câu hỏi | Em khuyên |
|---|---|---|
| 1 | Bố cục: A Bốn Phường Quanh Vua, B Dòng Sông Chết, C Kinh Thành Liền Khối | **A** |
| 2 | Cát đổi một lần sau đêm 1, hay đổi cả giữa ngày? | **Chỉ sau đêm 1.** Đổi giữa ngày kịch tính hơn nhưng có thể chôn người, và giống nước của Map 3 |
| 3 | Rương trong phường bị vùi thì mất luôn trong trận đó? | **Mất.** Có mất thì việc chọn mới đáng nghĩ. Túi của người chết thì không mất |
| 4 | Trùm Vị Vua Không Được Chôn và boss đêm Bọ Hung Khiêng Trời? | **Đồng ý cả hai** |
