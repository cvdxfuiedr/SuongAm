# Map 7 "Mỏ Đáy Lửa": trang ý tưởng

**ĐỂ DÀNH, CHƯA DUYỆT.** Ngày 2027-01-01 sếp dời ý này từ Map 5 sang Map 7. Chưa có mặt bằng, chưa dựng gì. Mọi con số là số tạm, số dòng code phải dò lại khi làm.

![Mặt cắt hướng A và hai hướng còn lại](anh-map7/mat-cat.png)

## Nét riêng
**Một cái hố khổng lồ xuống từng bậc: càng sâu đồ càng tốt, và càng xa đường chạy sương.** Lúc nào người chơi cũng phải tự hỏi: "xuống thêm một bậc nữa, hay thôi?"

**Cảnh nhớ nhất, "Trời Dưới Đáy":** bước vào thang máy cũ ở chân núi. Thang chạy xuống giếng tối chừng 4 giây, tưởng sắp tới đáy. Rồi vách giếng hết, thang treo giữa một hang rộng mênh mông, trần đầy tinh thể sáng như sao, và còn xuống tiếp 7 giây nữa. Đêm cuối đánh trùm ngay dưới bầu trời giả đó.

Khác bốn map trước: Map 1 công thành, Map 2 săn trong rừng, Map 3 canh giờ nước, Map 4 hai bờ soi nhau. Map 7 là **chọn độ sâu**.

## Ba hướng bố cục
| | A. Hố Bậc Thang (khuyên) | B. Ba Tầng Chồng | C. Chuỗi Hang |
|---|---|---|---|
| Một câu | Hố lộ thiên bốn bậc, cạnh đó là hang Trời Dưới Đáy | Ba sàn đè lên nhau, thông bằng giếng và thang | Bảy hang cạnh nhau, nối bằng hầm ray |
| Cảm giác sâu | Khá: đứng trên nhìn thấy đáy | Mạnh nhất | Yếu |
| Dễ biết mình ở đâu | Dễ: lò khổng lồ ở giữa, thấy từ mọi bậc | Khó nhất | Vừa: hang nào cũng có vách kín |
| Vòng sương | Dùng được luật đang có | Đứng ngay trên sân boss vẫn là "trong vòng", mà đường xuống rất xa | Dồn cả đội vào hầm hẹp |
| Chỗ đánh | Rộng, trời mở | Nhiều cột, trần thấp | Rộng trong hang, kẹt ở hầm |
| Việc bên code | Ít nhất trong ba hướng nhiều tầng | Nhiều nhất: bản đồ, chỗ sống lại, túi rơi | Ít |
| Độ nặng | Vừa | Nặng nhất | Nhẹ nhất |
| Rủi ro chính | Map rộng 3.600 mà hố sâu 150, có thể trông nông | Dễ lạc, đúng điều người chơi chê ở game khác | Giống đi hầm, chán nhanh |

**Vì sao khuyên A.** Mỗi chỗ trên map chỉ có **một sàn**. Nhờ vậy bản đồ nhỏ, chỗ sống lại và vòng sương đang có vẫn dùng được, mà vẫn có độ sâu và cảnh thang máy. Để hố không trông nông: vách bậc dựng đứng, ống khói Lò Rèn Mẹ vọt từ đáy lên cao hơn miệng hố. Chỗ này phải kiểm bằng mắt ngay ở khối thô.

## Hướng A chạy thế nào
| Tầng | Độ cao | Ánh sáng | Độ khó, đồ |
|---|---|---|---|
| 1. Miệng Hố | 0 | Xám lạnh ngoài trời | Dễ. Mọi người xuất phát ở đây |
| 2. Bậc Ray | -50 | Vàng đèn dầu | Vừa |
| 3. Bậc Lò | -100 | Cam lửa lò | Khó |
| 4. Đáy Lửa | -150 | Đỏ sẫm | Rất khó |
| 5. Trời Dưới Đáy | -200 | Xanh tím tinh thể | Rất khó, rương tốt nhất |

**Biết mình ở tầng nào.** Mỗi tầng một màu sáng, và không chỉ dựa vào màu: cột mốc khắc 1 tới 5 vạch ở đầu mọi dốc, tên tầng hiện lên khi bước vào. Bản đồ nhỏ ghi "Tầng 3", dấu của bạn hay rương ở tầng khác có mũi tên lên hoặc xuống.

**Đường lên xuống.**
- **Dốc rộng là đường chính**, rộng từ 24 stud cho cả đội chạy. Vách ngoài 8 dốc, vách giữa 6, vách trong 4, để chạy dọc vách không quá nửa phút là gặp dốc.
- **Cột hơi nóng** hất lên một bậc: dùng lại cột gió đang có, hất khoảng 65 stud.
- **Thang mỏ** là đường tắt. Sương tới hay thang hỏng thì vẫn đi dốc được, không ai bị kẹt.
- **Hang có ba lối:** thang dài, dốc từ Bậc Ray, và **Khe Nứt** từ Đáy Lửa. Khe Nứt là khe hở trời, không phải hầm, nên không có sàn nào đè lên nó.

**Rơi thì sao.** Rơi khỏi mép là xuống bậc dưới và chạy tiếp, không chết, không mất đồ. Trong code hiện nay em không thấy chỗ nào trừ máu vì rơi cao. Nhảy xuống vì thế là lối tắt có chủ ý. **Map không có vực chết.**

**Vòng sương.** Sương thu theo chiều ngang, trùm mọi độ cao như một cái ống. Ở hướng A điều này đúng ý, vì hai người cùng chỗ thì luôn cùng tầng. Việc phải giữ là đường vòng: từ chỗ xa nhất về sân boss không dài quá 1,65 lần đường thẳng. Code đang tính trung bình 1,3 lần. Máy sẽ đo điều này ở bước mặt bằng, không đạt thì thêm dốc.

**Chỗ đánh.** Mỗi bậc rộng khoảng 400 stud. Sáu sân boss phẳng, trống, bán kính 150: hai ở Miệng Hố, hai ở Bậc Ray, một ở Bậc Lò, một trong hang. Trại quái trống bán kính 34, sân boss nhỏ 45. Đồ trang trí dồn sát vách.

### Luật Lò Thở: dung nham dâng mà không chặn đường
Map 3 đã bị chê nhiều hồ, nên dung nham chỉ nằm trong **ba rãnh quanh Lò Rèn Mẹ**. Đường chính và sân boss luôn khô.
- **Lò hít vào:** rãnh cạn, xuống lấy rương và quặng dưới lòng rãnh.
- **Lò thở ra:** kẻng báo trước 20 giây rồi dung nham đầy rãnh. Lúc này lò đủ nóng: rèn ở Lò Rèn Mẹ được thêm một bậc, một lần mỗi người mỗi ngày.
- Mỗi lúc đều có cái để làm, không ai phải đứng chờ. Có cần gạt xả lò sớm.
- Lỡ dính dung nham thì bị đưa lên bờ và mất ít máu. Dung nham không tự giết người, đúng luật nước Map 3.

### 12 khu
| Tầng | Khu | Nét chính |
|---|---|---|
| 1 | **Xóm Thợ Mỏ** | Nhà gỗ, quán ăn nguội, lái buôn |
| 1 | **Bãi Xỉ** | Đồi xỉ đen thoải, xe goòng lật |
| 1 | **Sân Cân Quặng** | Cân khổng lồ, kho, lò rèn thường |
| 1 | **Nhà Thang Núi** | Cửa vào thang dài |
| 2 | **Ga Goòng** | Ray vòng quanh bậc, xe goòng chạy |
| 2 | **Dãy Chòi Treo** | Chòi và sàn gỗ dựa vách |
| 2 | **Trại Xích** | Nơi nhốt thợ mỏ, cứu được |
| 3 | **Phố Lò** | Hàng lò gạch, ống khói, ống bễ |
| 3 | **Xưởng Khuôn Đúc** | Khuôn tượng, búa máy |
| 4 | **Lò Rèn Mẹ** | Lò khổng lồ giữa đáy, ba rãnh dung nham |
| 5 | **Đồng Tinh Thể** | Trụ tinh thể, cỏ sáng thấp |
| 5 | **Làng Người Xuống Trước** | Làng thợ bỏ hoang dưới trời giả, sân trùm |

### Quái: 1 có sẵn, 8 mới
| Con | Cách đánh | Kiểu đòn đã có |
|---|---|---|
| Kẻ Ném Vạc | Đang có | vùng lửa |
| Thợ Mỏ Da Đá | Da chặn đòn nhẹ, đòn nặng làm vỡ | chém quạt |
| Phu Đẩy Goòng | Đẩy xe lao theo đường thẳng, né ngang là hụt | lao |
| Kẻ Gõ Kẻng | Yếu, nhưng gõ là cả trại kéo tới | thổi kèn báo động |
| Kẻ Kéo Bễ | Phun lửa hình quạt, báo trước lâu | chém quạt, vùng lửa |
| Lính Đèn Trán | Bắn đinh, thấy xa nhờ ngọn đèn trên trán | bắn thẳng |
| Rương Đói | Giả làm rương, nhìn kỹ thấy nắp thở | lao |
| Bọ Pha Lê | Chạy trốn, hạ được thì rơi đá mài | quái bỏ chạy, phải viết |
| Người Mọc Đá | Ở hang, đập đất thành sóng, sắp chết thì mọc gai quanh mình | sóng tròn |

### Boss
- **Năm boss nhỏ:**
  - Đồ Tể Hầm Rượu (có sẵn), Cai Ngục Kéo Xích (có sẵn, canh Trại Xích).
  - **Kẻ Thắp Lò:** đứng gần lửa thì hồi máu, kéo cần tắt lò thì yếu đi.
  - **Cặp Thợ Khoan:** một con khoan lao thẳng, một con đập sóng. Hạ một thì con kia nhanh hơn.
  - **Mẹ Bọ Pha Lê:** vỏ bật đòn nhẹ. Dụ nó húc trụ tinh thể thì nứt vỏ.
- **Boss đêm 1:** Cặp Chó Xích (có sẵn). **Đêm 2:** mượn một con đang có.
- **Trùm: Kẻ Rèn Sao Rơi** (mới). Búa và đe, mỗi nhát để lại vết cháy ngắn. Nửa máu thì bay lên trần hang, hóa thành sao rồi rơi xuống: vòng báo to, cả đội tản ra. Vừa rơi xong là lúc hở lớn nhất. Dùng lại kiểu "bay lên, bổ xuống" của Quỷ Đá Gọi Bão.

### Cơ quan, sự kiện, phòng ẩn
- **Thang mỏ:** dùng lại sàn kéo dây.
- **Xe goòng:** đẩy cho lao theo ray cán quái. Chỉ cán quái, không chở người, để tránh kẹt.
- **Cần tắt lò, tường nứt, đèn trụ, kẻng báo động, búa máy theo nhịp, trụ tinh thể rung** (đập cho đổ trúng quái).
- **Sáu phòng ẩn:** sau tường nứt ở Bãi Xỉ, hầm gạo Xóm Thợ, kho thuốc nổ ở Ga Goòng, lòng một lò tắt, dưới rãnh dung nham lúc cạn, hốc sau trụ tinh thể.
- **Ba sự kiện:**
  - **Cứu Thợ Mỏ:** mở xích tối đa ba người ở Trại Xích. Họ về mở sẵn rương và thang tắt. Nếu bên code nhận phần đồng minh thì đêm cuối họ vào đánh cùng.
  - **Chuyến Goòng Ma:** đoàn goòng chạy quanh Bậc Ray, chặn được thì có rương. Dùng lại luật đoàn xe tang.
  - **Mẻ Rèn Cuối:** giữ Lò Rèn Mẹ qua ba đợt quái. Dùng lại luật chuông lớn.

### Rương và đồ
- Khoảng 40 rương: Miệng Hố 12, Bậc Ray 10, Bậc Lò 8, Đáy 5, hang 5. Càng sâu bậc càng cao.
- **Vũ khí Giáo Móc:** đâm trúng thì kéo quái thường lại gần.
- **Đồ dùng:** **Vảy Lò** (chịu lửa 60 giây), **Đá Nặng** (hút quái lại một chỗ).
- **Bùa:** **Than Hồng** (đòn kết liễu nổ lan), **Đèn Xuống Sâu** (mỗi tầng xuống thêm thì đánh mạnh thêm một chút).
- **Đồ rơi:** Đá mài rơi nhiều dần theo độ sâu. Thợ Mỏ rơi Dầu Đèn, Bọ Pha Lê luôn rơi đá mài.

### Ba kiểu trời, mỗi trận bốc một
| Kiểu | Nhìn thấy | Đổi gì |
|---|---|---|
| **Mẻ Đỏ** | Mây đỏ, tàn lửa bay lên từ hố | Lò thở nhiều hơn một lần |
| **Khói Đè** | Khói xám dày trên Miệng Hố, xuống sâu lại trong | Trại Miệng Hố nhìn kém hơn, dễ lén |
| **Đêm Sao** | Trời quang, sao băng. Hang sáng nhất | Chắc chắn có Bọ Pha Lê ở mọi tầng |

Khói không che quái và dấu báo đòn trong tầm đánh.

### Chọn món dễ làm khối chặn
Vách bậc là Terrain nên hình và khối chặn là một. Nhà, lò, sàn, goòng đều từ khối hộp và tấm phẳng. Tinh thể dưới đất là trụ cạnh thẳng, to, chặn bằng khối nêm. Tinh thể nhỏ chỉ ở trần, không ai với tới. **Không làm:** lưới, xích chăng ngang đường, vòm cong, đá vụn ngang hông.

## Cần bên code đồng ý
Em đọc nhánh mới nhất có code là `map3-co-che` (1bf8f32). Số dòng dưới đây theo bản đó, **không phải** `src/` nằm trong nhánh này, vì bản ở đây cũ hơn.

**Đang chạy được, chỉ cần dùng lại**
| Việc | Ở đâu |
|---|---|
| Vòng sương chỉ tính ngang, không tính độ cao | `src/shared/FogLogic.luau:96` |
| Thang: chạy 18 stud một giây, dài tối đa 200, sàn 13 x 13 | `src/shared/RungLogic.luau:27` và `:64`, `src/server/CoQuanRung.luau:347` |
| Chống gian lận đã chấp nhận người đứng trên thang | `src/server/CoQuanRung.luau:357` |
| Cột gió hất khoảng 65 stud | `src/shared/DiChuyenLogic.luau:28` |
| Dâng theo giờ, báo trước, đưa người lên bờ, không giết | `src/shared/NuocLogic.luau:10-28` |
| Quái dò đất từ ngang đầu xuống, không dính trần | `src/server/Mobs.luau:53` |
| Túi rơi đúng tầng đang đứng | `src/server/Run.luau:165` |
| Máy quay không chui tường | `src/client/MayQuay.luau:23` |

**Việc phải xin**
| # | Việc | Vì sao | Cỡ |
|---|---|---|---|
| 1 | Khai báo Map 7 | Khung map dựng sẵn chỉ nhận map 2, 3 (`RunConfig.luau:5`). Danh sách đất chưa có `Map7` (`MatDat.luau:5`), thiếu thì máy quay chui tường | Nhỏ |
| 2 | Số độ cao riêng | Tia tìm chỗ sống lại chỉ tới -140 (`DatDung.luau:9`), dưới -45 bị coi là lọt map (`:11`). Map 7 xuống tới -200 | Nhỏ |
| 3 | Sân đêm 3 cố định trong hang | Ba sân đang bốc ngẫu nhiên (`MapRieng.luau:45`) | Nhỏ |
| 4 | Số tầng và mũi tên lên xuống trên bản đồ | Bản đồ chỉ tô chỗ cao sáng, chỗ thấp tối (`BanDoView.luau:331`) | Vừa |
| 5 | Dung nham dâng | Luật nước đang chỉ bật cho Map 3 (`Nuoc.luau:17`) và dùng một mực chung cho cả map. Cần chỉ tính trong rãnh, nếu không người ở hang -200 sẽ bị coi là chìm | Vừa |
| 6 | Trùm, boss nhỏ, quái, vũ khí mới | Như mọi map | Lớn |
| 7 | Thợ mỏ đánh giúp đêm cuối | Chưa thấy luật đồng minh nào trong phần quái. Đi chung với Bóng Của Mình ở Map 4. Không có vẫn chơi trọn map | Lớn, để sau |

**Một điều bên vẽ phải tự giữ:** chỗ sống lại được dò từ trên trời và chỉ nhìn thấy Terrain (`DatDung.luau:54`). Vì vậy trần hang và ngọn núi phải dựng bằng khối, không dùng Terrain. Làm đúng thì hang không cần code riêng; làm sai thì người sống lại trên nóc núi.

## Rủi ro và cách tránh
| Rủi ro | Cách tránh |
|---|---|
| **Nặng** vì đứng trên nhìn thấy cả hố. Trần 720 nghìn tam giác, 585 lượt vẽ; mục tiêu 480 | Nhà ở bậc dưới có bản đơn giản khi nhìn từ xa. Gộp khối theo bậc. Trần hang dùng vài khuôn tinh thể lặp lại. Ở trong hang thì cất phần hố. Đo ngay ở khối thô, góc xấu nhất là mép Miệng Hố nhìn vào lò |
| **Máy quay kẹt trong hang** | Trần cao khoảng 100 tới 140 stud, hang rộng khoảng 1.000. Không có hầm thấp dưới 20 stud trên đường chính |
| **Quái sinh trên nóc hoặc dưới trần** | Mốc quái ghi sẵn độ cao. Máy kiểm từng mốc: có sàn dưới chân, có ít nhất 20 stud trống trên đầu |
| **Quái đứng ngẩn khi người nhảy bậc** | Trại cách mép từ 40 stud. Phải chơi thử: quái có về chỗ hay đứng dồn ở mép |
| **Đứng trên mép bắn xuống boss** | Sân boss cách vách trên đủ xa; đêm boss vốn đã khóa vòng sân |
| **Lạc đường** | Lò Rèn Mẹ ở giữa làm mốc, màu và số vạch từng tầng, dốc nào cũng có hai đèn |
| **Sương đuổi người dưới sâu** | Nhiều dốc, cột hơi nóng, hang ba lối. Người máy chạy thử từ chỗ xa nhất của mọi tầng |
| **Thang dài: đồng đội bị bỏ lại, máy yếu chưa tải kịp hang** | Thang đợi 1,2 giây, gọi được từ hai đầu. Đoạn giếng tối là lúc tải hang. Thử với ba người và máy yếu ở khối thô |
| **Hang quá sáng hoặc quá tối** | Sàn hang luôn đủ sáng để thấy quái; tinh thể trần chỉ để ngắm |

## Cân bằng: ghi dở
Sếp hỏi map này có cân bằng không. Chưa viết xong, mới có ba điều cần giữ khi làm tiếp:
- **Lao thẳng xuống đáy:** bậc đồ cầm được đã bị khóa theo cấp 1, 3, 6, 10 (`src/shared/LevelLogic.luau`, `TIER_AT`), nên xuống sớm chưa chắc dùng được đồ. Quái sâu còn phải khó hơn hẳn, và tầng trên phải đủ đồ đánh boss đêm.
- **Rương:** dự kiến 40 là ít hơn các map đã có mốc (Map 1: 64, Map 2: 54, Map 3: 63). Phải nâng lên.
- **Thợ mỏ giúp đánh trùm:** chưa tính phần sát thương cho một người và ba người.

## Học từ đâu
**Em mới đọc bản tóm tắt của máy tìm kiếm, chưa mở bài gốc.** Đây là ý kiến báo và người chơi lẻ, không phải khảo sát. Chỉ lấy ý, không lấy tên, hình hay bố cục.

| Nguồn | Người chơi nói | Mình làm |
|---|---|---|
| [PC Gamer](https://pcgamer.com/some-of-elden-rings-best-moments-are-buried-deep-underground), [Gamepressure](https://www.gamepressure.com/editorials/elden-ring-the-location-that-made-fall-in-love/za53b) | Khen thang dài mở ra vùng ngầm trần sáng như sao, không ngờ tới | Trời Dưới Đáy |
| [OpenCritic](https://opencritic.com/news/26106/elden-ring-nightreigns-dlc-is-still-sitting-at-mostly-negative-reviews-on-steam-thanks-to-its-garbage-map), [Vaporlens](https://vaporlens.app/app/3531720/elden_ring_nightreign_the_forsaken_hollows) | Chê map nhiều tầng của bản mở rộng Nightreign: khó tìm đường, nhiều chỗ rơi | Một chỗ một sàn, không vực chết |
| [GamingBolt](https://gamingbolt.com/elden-ring-nightreign-the-forsaken-hollows-review-the-dreg-heap) | Cũng có người khen: nhiều tầng làm việc chọn đường đáng nghĩ hơn | Giữ độ sâu làm luật chính |
| [Backloggd 1](https://backloggd.com/u/hue/review/1111987/), [2](https://backloggd.com/u/Osiera/reviews/), [Shacknews](https://www.shacknews.com/article/138144/tloz-tears-of-the-kingdom-review-score?amphtml=1) | Vùng ngầm của Tears of the Kingdom: có người chê trống, tối, lặp lại; có người thích lúc thắp sáng | Hang nhỏ mà đầy, tự sáng |

## Sếp chọn giúp
| # | Câu hỏi | Em khuyên |
|---|---|---|
| 1 | Hướng nào: A Hố Bậc Thang, B Ba Tầng Chồng, C Chuỗi Hang | **A** |
| 2 | Trùm đêm cuối luôn đánh trong hang Trời Dưới Đáy? | **Có.** Cảnh đẹp nhất dành cho trận lớn nhất. Đổi lại, đêm cuối lần nào cũng ở một chỗ |
| 3 | Hang mở từ ngày 1 hay ngày 2? | **Ngày 1.** Ai dám xuống sớm thì được đồ tốt, đúng nét của map |
| 4 | Dung nham chỉ nằm trong rãnh ở đáy, không dâng ngập cả tầng? | **Chỉ trong rãnh.** Dâng cả tầng thì hoành tráng hơn nhưng lặp lại lỗi hồ chặn đường ở Map 3 |
