# Cơ chế trong map, áp dụng cho mọi map

Bản đề xuất 1, ngày 2026-12-28, bên đồ họa soạn. **Chưa có gì trong này được viết code. Chưa bàn với bên code.**
Đọc kèm: [ke-hoach-6-map.md](ke-hoach-6-map.md) (quái, trùm, vật phẩm từng map), [co-che-game.md](co-che-game.md) (cái đang chạy).

## Nguyên tắc
- **Một bộ code, sáu lớp áo.** Mỗi cơ quan viết một lần; map chỉ đặt hình và mốc. Map sau chỉ đổi hình.
- **Học cách chơi, không chép hình, tên hay bố cục.**
- **Báo trước ít nhất 0,5 giây** như mọi đòn trong game: có hình, có tiếng.
- **Chơi một mình vẫn qua được.** Không món nào bắt buộc hai người.
- **Quái cũng dính bẫy**, để bẫy thành vũ khí của người chơi.
- **Không chặn chỗ đánh boss:** bẫy và cửa nằm ngoài vòng 140 stud của sân boss, trừ sương cửa.

## Đã có, chỉ cần dùng lại
Tường giả, tháp ấn (đập 3 ấn thì mở cửa), hầm mộ tốn chìa, cổng pháo đài khóa, kho báu theo bản đồ, quặng đập được, cột gió, dây gió, lò rèn, ba sự kiện (đoàn xe tang, mưa tàn lửa, kẻ săn), lên cấp ở Trụ Chuông.

## 1. Bộ cơ quan chung (12 món)
Đợt A dễ và đáng làm trước, B vừa, C khó. Cột "Học từ" có dấu * là lấy theo hiểu biết chung về game đó, chưa đối chiếu lại trang nguồn.

| # | Cơ quan | Cách chạy | Người chơi được gì | Học từ | Đợt |
|---|---|---|---|---|---|
| 1 | **Cửa lối tắt** | Chỉ mở được từ phía trong, mở rồi thì mở tới hết trận | Đường về ngắn, chạy sương kịp | Dark Souls* | A |
| 2 | **Cần gạt** | Giữ nút 1 giây. Nối với cửa, cầu, thang máy hoặc bẫy | Tự chọn mở đường nào | Pháo đài bẫy của Dark Souls | A |
| 3 | **Thang máy** | Đứng lên bàn đạp thì chạy, có cần gọi ở hai đầu | Lên tường, lên tháp nhanh | Dark Souls | B |
| 4 | **Cầu sập** | Rung 1 giây rồi gãy, 60 giây sau mọc lại. Rơi thì về mép | Dụ quái lên cầu cho rơi | Dòng Souls* | B |
| 5 | **Bàn đạp bắn tên** | Phiến đá lún thấy rõ, 0,5 giây sau tường bắn 3 tên | Dụ lính giẫm lên | Dark Souls | A |
| 6 | **Bẫy nặng** | Lưỡi đung đưa hoặc đá lăn theo nhịp cố định. Có cần gạt để đổi hướng | Lấp hố, phá tường, cán quái | Dark Souls | B |
| 7 | **Tường nứt** | Khác tường giả: thấy vết nứt, phá bằng đòn nặng, bom hoặc dụ boss húc | Phòng có rương | Dark Souls | A |
| 8 | **Đèn trụ** | Thắp thì sáng tới hết trận, quái phục kích quanh đó lộ ra | Đánh dấu đường cho đồng đội | Tự nghĩ | A |
| 9 | **Kẻ báo động** | Lính đứng cạnh kèn, chiêng, chuông. Thấy người 1,5 giây thì báo, lính quanh 90 stud kéo tới. Chết trong một đòn | Hạ lén trước thì trại dễ hẳn | Sekiro | A |
| 10 | **Nỏ lớn** | Ngồi vào bắn, 6 phát thì nóng. Lính cũng dùng được | Bắn quái dưới sân, làm choáng boss ngoài map | Elden Ring* | B |
| 11 | **Sương cửa sân boss** | Đêm xuống mới thành tường sương, bước qua là không ra được | Biết rõ đâu là sân boss | Dòng Souls* | A |
| 12 | **Vùng mắt lửa** | Nhìn thẳng vào ngọn tháp thì thanh điên đầy dần, núp sau tường thì tan. Hạ hết kẻ cúng quanh tháp để tắt | Cả đội chọn 1 phúc lành | Nightreign | C |

**Trời và tiếng theo khu:** bước vào khu nào thì màu trời, sương mỏng, tiếng nền đổi dần trong 3 giây. Chỉ chạy trên máy người chơi, không ảnh hưởng thắng thua. Đợt A.

## 2. Sự kiện trong ngày (thêm 5 vào 3 cái đang có)
Vẫn tối đa một sự kiện mỗi trận như đang chạy.

| Sự kiện | Chuyện gì xảy ra | Cách thắng | Thưởng | Học từ | Đợt |
|---|---|---|---|---|---|
| **Rung chuông lớn** | Người chơi tự bấm. Quái tinh nhuệ kéo tới 3 đợt | Giữ chuông 60 giây | Phúc lành mạnh cho cả đội | Chuông nguyền của Sekiro: quái mạnh lên, đồ rơi nhiều hơn | B |
| **Bầy hút cấp** | Đám ruồi tro bám theo, để dính lâu mất 1 cấp (tối đa 2) | Lần theo đám ruồi tới con chúa, hạ nó | Trả đủ cấp, thêm Đốm Sáng khi đánh trúng | Nightreign | B |
| **Kẻ đòi nợ** | Cả đội bị giảm 20% máu tối đa | Trả Đốm Sáng, chỉ một người cần trả, hoặc đánh thắng hắn | Hết lời nguyền, mua được một giao kèo | Nightreign | C |
| **Sao rơi** | Vòng báo to 10 giây, sao rơi để lại hố và một boss | Hạ boss trong hố | Đá mài, bùa | Nightreign | B |
| **Lăng đi rong** | Một ngôi mộ lớn đi chậm quanh map cả ngày | Đánh vào chân cho quỳ xuống rồi vào | Nhân đôi một vũ khí | Nightreign, Elden Ring* | C |

## 3. Áo riêng của từng map

| Map | Cửa, cần gạt, thang máy | Bẫy riêng | Kẻ báo động | Trời, tiếng theo khu |
|---|---|---|---|---|
| 1 Thành Chuông Câm | Cổng phụ, lồng nâng lên mặt tường, cửa sắt cống ngầm | Tên trong tường, chuông treo rơi | Kẻ Thổi Kèn | Phố: gió lùa. Tháp: tiếng chuông rè. Đồi: tro bay |
| 2 Rừng Tro Tàn | Rễ khô cắt được, sàn gỗ kéo bằng dây | Thân cây lăn, hố gai che lá | Quạ đậu cành | Tro dày dần, tiếng than nổ |
| 3 Đầm Chuông Chìm | Cửa cống xả nước: mực nước hạ, lộ đường | Cầu gỗ mục, vòi độc | Chuông thuyền | Mưa nặng, ếch, nước nhỏ giọt |
| 4 Thành Băng Gương | Gương xoay chiếu sáng mở cửa | Băng rơi, sàn nứt | Tượng Canh | Tuyết xiên, gió hú trong hành lang |
| 5 Mỏ Đáy Lửa | Thang máy lớn xuống từng tầng, xe goòng | Dung nham dâng theo giờ, đá lăn | Kẻ gõ kẻng | Càng sâu càng đỏ, tiếng búa |
| 6 Tu Viện Trên Mây | Cầu xích quay, lồng treo | Gió giật theo nhịp, búa chuông đung đưa | Tu sĩ gõ mõ | Mây trôi dưới chân, tiếng tụng |

## 4. Quái, boss nhỏ và vật phẩm đi theo cơ quan
Thêm ngoài danh sách đã có trong kế hoạch 6 map. Mỗi map một bộ ba, ưu tiên kiểu đòn code đã có (chém quạt, lao, bắn thẳng, vòng nổ, sóng tròn, giơ khiên).

| Map | Quái canh cơ quan | Boss nhỏ gắn với map | Vật phẩm |
|---|---|---|---|
| 1 | **Lính Nỏ Tường**: ngồi nỏ lớn, hạ rồi thì mình dùng nỏ | **Kẻ Kéo Chuông**: quăng chuông xích quét vòng. Đứng dưới chuông treo thì dụ được chuông rơi trúng nó | **Chìa Lối Tắt** (mục 5.4) |
| 2 | **Kẻ Gài Bẫy**: vừa lùi vừa thả bẫy gai, bẫy cũng dính quái | **Lợn Than**: húc thẳng, dụ húc tường nứt để mở phòng | **Túi Bẫy Gai**: thả một bẫy |
| 3 | **Kẻ Giữ Cống**: chạy về vặn nước dâng khi thấy người | **Mụ Lưới Chìm**: thả lưới làm chậm, mạnh khi nước cao, yếu khi đã xả nước | **Ủng Bấc**: 60 giây đi nước độc không đau |
| 4 | **Lính Vỏ Băng**: vỏ chặn đòn nhẹ, chất lửa làm vỡ | **Bóng Sau Gương**: chỉ lộ thân thật khi bị gương chiếu | **Bột Soi**: lộ tường giả và quái nấp quanh 40 stud |
| 5 | **Phu Đẩy Goòng**: đẩy xe lao theo ray | **Kẻ Thắp Lò**: đứng gần lửa thì hồi, kéo cần gạt tắt lò thì yếu | **Vảy Lò**: chịu lửa 60 giây |
| 6 | **Tu Sĩ Kéo Chuông**: rung thì gió đổi hướng | **Người Quét Mây**: quét gió đẩy lùi, chọn lúc gió lặng mà áp sát | **Chuông Tay**: làm quái quanh 25 stud khựng 2 giây, không ăn với boss |

## 5. Vật phẩm dùng chung cho mọi map
Đối chiếu với `buoc-10` ngày 2026-12-28. Con số là đề xuất, phải chạy thử rồi mới chốt.

**Đang có, không làm trùng:** 7 đồ dùng (Thuốc Thể Lực, Bom Lửa, Dao Ném, Mỡ Lửa, Bụi Sao, Bùa Trốn Sương, Bùa Hồi Sinh); bùa tăng chỉ số; 8 loại vũ khí; 6 chất (lửa, sét, thánh, máu, băng, độc).

### 5.1. Đồ dùng một lần (thêm 10)
Túi hiện chỉ mang 4 loại, nên mỗi món phải đáng để đổi chỗ.

| Món | Tác dụng | Dùng khi | Học từ | Đợt |
|---|---|---|---|---|
| **Mảnh Sành** | Ném ra tiếng, quái thường quanh đó quay sang nhìn 4 giây | Lén qua kẻ báo động, dụ lính giẫm bẫy | Sekiro | A |
| **Nắm Tro** | Ném gần, quái thường khựng 1 giây, boss không khựng | Cứu bạn đang bị vây | Sekiro | A |
| **Kẹo Lặng** | 20 giây quái khó thấy mình, đánh là hết | Vượt trại đông | Sekiro | A |
| **Đầu Lâu Mồi** | Đặt xuống, quái thường kéo tới 6 giây. Lính giáp sắt không bị lừa | Gom quái cho cả đội đánh | Dark Souls | A |
| **Đá Màu** | Thả tối đa 5 viên sáng, cả đội thấy trên bản đồ | Chỉ đường, đánh dấu rương | Dark Souls | A |
| **Bùa Khóa Máu** | Địch trúng thì 15 giây không hồi máu được | Boss, quái biết hồi máu | Dark Souls | B |
| **Ống Nhòm** | Nhìn xa, lộ boss và rương trong tầm nhìn 30 giây | Chọn đường đầu ngày | Sekiro, Dark Souls | B |
| **Tượng Về Nhà** | Đọc 5 giây, bay về Trụ Chuông gần nhất đã chạm. Bị đánh thì hỏng | Sương đuổi tới nơi | Sekiro, Dark Souls | B |
| **Mỡ Đổi Chất** | 30 giây vũ khí mang chất in trên lọ (6 loại lọ) | Đánh đúng điểm yếu của boss | Dòng Souls* | B |
| **Bình Chung** | Ném xuống, ai đứng trong vòng hồi 30% máu | Cả đội yếu máu | Tự nghĩ | B |

### 5.2. Bùa có luật riêng (thêm 8)
Khác bùa hiện có: không chỉ cộng chỉ số mà đổi cách chơi. Mỗi người đeo **một** lá.

| Bùa | Được | Mất | Đợt |
|---|---|---|---|
| **Cục Đỏ** | Khó bị ngắt đòn, đánh mạnh thêm 12% | Không dùng được Bùa Hồi Sinh, bạn cứu lâu gấp rưỡi | A |
| **Chuông Quỷ** | Cả đội nhặt thêm 35% Đốm Sáng | Quái quanh cả đội trâu thêm 20%. Tháo ra thì hết cả hai | B |
| **Dây Buộc Đôi** | Đứng gần một đồng đội thì cả hai giảm 10% đòn nhận | Đứng một mình thì không được gì | A |
| **Vỏ Kiếm Rỗng** | Đỡ chuẩn hồi 15 thể lực | Đỡ thường tốn thêm 20% | A |
| **Đồng Xu Vỡ** | Rương mở thêm một lựa chọn | Mở rương mất 10% máu | B |
| **Mắt Đèn** | Thấy tường nứt và bẫy phát sáng nhẹ trong 30 stud | Không | A |
| **Nhẫn Kẻ Cuối** | Đồng đội gục hết thì mạnh thêm 25%, hồi 30% máu, một lần mỗi đêm | Bình thường không có tác dụng | B |
| **Giày Mèo** | Chạy không gây tiếng, đánh lén đau hơn 30% | Máu tối đa giảm 8% | B |

"Cục Đỏ" và "Chuông Quỷ" học từ Sekiro. Các lá còn lại tự nghĩ.

### 5.3. Vũ khí
Kế hoạch 6 map viết trước `buoc-10`, nay ba món đã trùng. Sửa như sau:

| Map | Kế hoạch cũ | Nay | Điểm riêng |
|---|---|---|---|
| 1 | Đại Kiếm | Trùng Kiếm Bản, đổi thành **Khiên Gươm** | Giơ khiên mà vẫn đi được, đỡ xong đâm trả |
| 2 | Lưỡi Hái | Trùng, đổi thành **Rìu Đôi** | Đòn nặng ném một rìu rồi thu về |
| 3 | Búa Xích | Giữ | Vượt qua khiên |
| 4 | Kiếm Cong | Giữ | Dễ đỡ chuẩn hơn |
| 5 | Búa Rèn | Trùng Búa Tạ, đổi thành **Giáo Móc** | Đâm trúng thì kéo quái thường lại gần (học từ Sekiro) |
| 6 | Song Đao | Giữ | Nhanh, nạp chiêu cuối mau |

Mỗi vũ khí mới cần hình, bộ động tác và cân lại sát thương. Đợt C.

### 5.4. Đồ để đi khám phá (cả đội dùng chung, thêm 4)
| Món | Tác dụng | Lấy ở đâu | Đợt |
|---|---|---|---|
| **Chìa Lối Tắt** | Mở một cửa lối tắt từ phía ngoài, là món riêng của Map 1, map khác cũng rơi | Đội trưởng, lính canh cơ quan | A |
| **Mảnh Bản Khắc** | Đủ 3 mảnh thì hiện một phòng bí mật | Rương lẻ | B |
| **Dầu Đèn** | Thắp được đèn trụ lớn: sáng rộng gấp đôi và đẩy sương mỏng ra | Thùng, lái buôn | B |
| **Vật Tế** | Đặt ở bàn thờ trước sân boss: boss mạnh hơn, thưởng thêm một lựa chọn | Boss ngoài map | B |

### 5.5. Rơi ở đâu
| Chỗ | Nên có |
|---|---|
| Trại nhỏ, thùng | Mảnh Sành, Nắm Tro, Đá Màu, Đầu Lâu Mồi |
| Nhà nguyện, nhà thờ | Bình Chung, Bùa Khóa Máu |
| Rương quý, tháp ấn | Bùa có luật riêng |
| Lái buôn | Kẹo Lặng, Mỡ Đổi Chất, Dầu Đèn, Tượng Về Nhà |
| Chòi, tháp canh | Ống Nhòm, Mảnh Bản Khắc |

## 6. Chỗ đặt ở Map 1
Đặt lên mốc đã có trong `tools/map1/bo-cuc.json`, không đổi bố cục.

| Chỗ | Cơ quan | Số |
|---|---|---|
| Cổng phụ, đoạn tường vỡ, cổng chính | Cần gạt, cửa. Mỗi trận mở 2 trong 3 như kế hoạch | 3 |
| Mặt tường thành | Lồng nâng, nỏ lớn (`diemThem` đã có mốc) | 2 lồng, 3 nỏ |
| Lòng tháp chuông | Bàn đạp bắn tên ở vế thang thứ ba, cửa lối tắt ra gian thờ | 1 mỗi thứ |
| Nóc tháp | Rung chuông lớn, xong rồi mới gặp Vị Vua Rỗng | 1 |
| Phố | Tường nứt, đèn trụ, kẻ báo động ở trại lính | 3, 8, 4 |
| Cầu dẫn nước | Cầu sập ở hai nhịp gãy | 2 |
| Mỏ đá | Đá lăn trên dốc, cần gạt đổi hướng | 1 |
| Sáu sân boss | Sương cửa | 6 |

## 7. Cần bên code
- Bản đồ hiện đang nạp một map duy nhất. Nên để **map tự khai cơ quan** bằng thẻ `CollectionService` (ví dụ `CoQuan_CanGat`) và thuộc tính `Id`, `Noi` (Id món được nối), `TreMs`. Map mới không phải sửa code.
- Trạng thái (mở, đã sập, đã thắp) do server giữ, hình chỉ chạy theo.
- Thang máy, cầu sập, gió đẩy phải báo cho `ChongHack`, không thì người chơi bị kéo về.
- Cửa và cầu động chạm tới đường đi của quái trong `MobLogic`.
- Quái, boss mới vào `MobConfig` và `Boss/`, cân bằng cho 1, 2, 3 người. Đang trùng file với `buoc-10`.
- Đồ dùng mới thêm vào `DoDungLogic`, chữ ở `Chu/DoDung.luau`, hình tên `Du_...` trong `art/`. Mảnh Sành, Đầu Lâu Mồi, Kẹo Lặng cần quái có chỗ nhận tiếng động và mức chú ý; phải xem `MobLogic` đã có chưa.
- Bùa có luật riêng cần chỗ móc vào lúc đỡ, lúc gục, lúc nhặt; khó hơn bùa cộng chỉ số.
- Đề nghị làm **Đợt A trước, ở Map 1**, gom trong file mới (ví dụ `src/server/CoQuan.luau`, `src/client/CoQuanView.luau`), chỉ thêm một dòng gọi trong file cũ.

## Nguồn đã đọc
- Sự kiện Nightreign: https://eldenring.wiki.gg/wiki/Nightreign:Special_Events
- Các loại địa điểm Nightreign: https://eldenring.wiki.gg/wiki/Nightreign:Locations
- Bẫy, cần gạt, thang máy, lối tắt của Dark Souls: https://darksouls.wikidot.com/sen-s-fortress
- Lính báo động của Sekiro (đọc qua tóm tắt tìm kiếm): https://www.gamepressure.com/sekiro-shadows-die-twice/stealth/zbc06b
- Vật phẩm Sekiro: https://sekiroshadowsdietwice.wiki.fextralife.com/Items và https://sekiroshadowsdietwice.wiki.fextralife.com/Prosthetic_Tools
- Đồ dùng Dark Souls (trang cũ, 2013): https://darksouls.wikidot.com/consumables
- Trang vật phẩm Elden Ring và Nightreign mở được nhưng chỉ có tên và hình, không ghi tác dụng, nên không lấy ý từ đó.
