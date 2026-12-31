# Map 4: ba hướng ý tưởng

**Sếp đã chọn hướng A ngày 2026-12-31.** Hướng B và C giữ lại để tham khảo. Mặt bằng của hướng A: [map4-mat-bang.md](map4-mat-bang.md). Hai món thêm cho map này, Bóng Của Mình và trạng thái thành: [mon-hut-nguoi-choi.md](mon-hut-nguoi-choi.md).

## So nhanh
| | A. Thành Băng Gương | B. Thung Lũng Kim Giờ | C. Đèo Người Khổng Lồ Ngủ |
|---|---|---|---|
| Một câu | Hai bờ hồ soi nhau: một bờ đã sập, một bờ còn nguyên | Bóng một cây kim khổng lồ quét quanh map, bóng tới đâu nơi đó thành đêm | Ba người khổng lồ đóng băng làm núi, đánh thức thì đất đổi hình |
| Luật riêng | **Soi Bóng**: việc làm bên này đổi bên kia, có cổng gương để qua lại | **Giờ Bóng**: khu nằm trong bóng khó hơn, đồ tốt hơn, giờ báo trước | **Trở Mình**: mỗi trận một lần, tay chân dời, mở đường này đóng đường kia |
| Khác Map 1 (công thành) | Không vây hãm, không tường giữa map; thành trải hai bên hồ | Dễ giống nhất, vì cây kim ở giữa giống tòa thành giữa Map 1 | Không có thành |
| Khác Map 2 (rừng hai tầng) | Hai nửa nằm cạnh nhau, không chồng tầng | Một mặt đất | Leo lên thân người, vẫn dễ gợi lại leo rễ |
| Khác Map 3 (nước lên xuống) | Đất đứng yên, người chọn lúc qua lại | Bóng chạy theo giờ, hơi giống nước chạy theo giờ | Đất đổi một lần do người chơi bấm |
| Rủi ro chính | Hai nửa trông lặp nhau; máy yếu tải chậm khi qua cổng | Người chơi đứng chờ bóng tới | Đất động dễ kẹt người, lọt sàn |
| Độ khó làm | Vừa | Dễ nhất | Khó nhất |
| Dùng lại được | Nữ Hoàng Gương, Vệ Binh Lễ, Kẻ Săn, Kẻ Gác Quan Tài | Kẻ Săn | Gần như làm mới hết |

**Vì sao nghiêng về A.** Luật đánh của trùm Nữ Hoàng Gương đã có sẵn và khớp luôn với luật map. Người chơi có lựa chọn thật: ở bờ dễ hay sang bờ khó để lấy đồ cao. Luật không làm ai trơn, chậm hay mù. Mỗi cặp công trình vẽ một khung rồi làm hai lớp vỏ, nên đỡ công vẽ.

## Hướng A: Thành Băng Gương
Thành của những người thợ kính. Nữ Hoàng soi mình xuống hồ quá lâu, đến khi thành thật sập thì cái bóng vẫn còn đứng đó.

### Luật Soi Bóng
1. **Hai bờ.** Nam là Bờ Thật: đổ nát, tuyết, ban ngày. Bắc là Bờ Gương: đúng công trình đó nhưng còn nguyên, đêm trăng, quái mạnh hơn, đồ cao hơn. Hai bờ cùng nằm trên một map, cách nhau một mặt hồ băng.
2. **Đi qua lại.** Luôn chạy bộ qua hồ được. Có thêm **8 cặp Cổng Gương**: giữ nút 1 giây là sang chỗ soi bên kia. Cổng mở 10 giây cho cả đội, mỗi người chờ 20 giây mới dùng lại.
3. **Làm bên này, đổi bên kia.**
   - Dọn một trại thì trại soi bên kia còn nửa quân.
   - Rương đôi: mở một cái thì cái kia đóng. Bên Thật cho xem trước món đồ. Bên Gương không cho xem, nhưng món cao hơn.
   - Cửa kẹt bên này thì mở từ bên kia.
4. **Trong trận boss** cổng tắt, đánh như mọi map.

### Giữ cho luật không gây bực
- Băng **không trơn**, tuyết **không làm chậm**. Bão chỉ là hạt bay xa, không che tầm nhìn gần.
- Không ai bị kéo sang bờ kia khi chưa bấm.
- Đầu cổng bên kia đã nằm trong sương thì cổng khóa và hiện chữ "Bên kia đã chìm trong sương".
- Đứng sát gương thấy bóng quái đang ở đầu bên kia, để khỏi bước vào giữa bầy. Đầu ra được an toàn 2 giây.
- Hai bờ khác nhau ở dáng công trình và ánh sáng, không chỉ ở màu, để người khó phân biệt màu vẫn nhận ra.

### Chạy trên điện thoại
- Ánh sáng hai bờ đổi ở từng máy, máy chủ không phải làm gì thêm.
- Gương **không phản chiếu thật**, chỉ là tấm sáng có hình bóng. Phản chiếu thật quá nặng.
- Nút cổng là nút tương tác đang có.
- Trước khi sang, máy chủ gọi tải trước chỗ đến (`RequestStreamAroundAsync`). Lệnh này không bảo đảm tải kịp, nên phải có màn chuyển ngắn và phải đo trên máy yếu.

### 12 khu
Năm cặp soi nhau và hai khu trên hồ.

| Bờ Thật | Độ khó | Bờ Gương | Độ khó | Nét chính |
|---|---|---|---|---|
| Phố Thổi Kính | dễ | Phố Không Người | vừa | Ngõ thợ, lò kính. Bên Gương đèn sáng, bàn ăn còn nóng mà không có ai |
| Bãi Xe Trượt Gãy | dễ | Bến Xe Trượt | vừa | Xe trượt, kho đá lạnh, lò rèn (chỉ ở Bờ Thật) |
| Nhà Hát Sập | vừa | Nhà Hát Đủ Chỗ | khó | Ghế vòng cung. Bên Gương khán giả ngồi kín, vỗ tay khi có người ngã |
| Vườn Tượng Vỡ | vừa | Vườn Tượng Thở | khó | Bên Thật tượng gãy. Bên Gương tượng còn sống |
| Đài Sao Mù | khó | Đài Sao Sáng | rất khó | Điểm cao nhất, nhìn được cả hai bờ |

- **Hồ Gương** (vừa): mặt băng dày, trại thợ cắt băng, lỗ câu.
- **Cung Gương** (rất khó): đảo giữa hồ, ngai của Nữ Hoàng, bàn bản đồ. Vào bằng hai cầu hoặc hai dốc.

### Quái
| Con | Có sẵn hay mới | Cách đánh |
|---|---|---|
| Vệ Binh Lễ | Có luật (`VeBinhLe`) | Đi hàng, giữ đội hình |
| Kiếm Sĩ Gương | Mới, dựa luật gạt của Kẻ Gác Quan Tài | Gạt đòn nhẹ rồi trả đòn, sợ đòn nặng |
| Thầy Đèn Băng | Mới | Vẽ vòng băng dưới chân, báo trước, bước ra là thoát |
| Lính Vỏ Băng | Mới | Vỏ chặn đòn nhẹ, đòn nặng hoặc lửa làm vỡ |
| Tượng Canh | Mới | Đứng im, lại gần thì hú gọi bầy; đập vỡ trước là yên |
| Khán Giả | Mới | Ngồi yên, ai đánh gần thì đứng dậy cả hàng |
| Thợ Kính Rỗng | Mới | Ném bình kính, để lại vùng cháy nhỏ |
| Chó Kéo Xe | Mới | Chạy từng đôi, vồ thẳng |

Quái Bờ Gương dùng chung dáng với Bờ Thật, khác lớp vỏ và thêm một đòn.

### Boss
- **Năm boss nhỏ:** Kẻ Gác Quan Tài (Nhà Hát Sập, có luật `CanhMoKiem`), Kẻ Săn Trong Sương (Vườn Tượng Thở, có luật `KeSan`), Bóng Sau Gương (Nhà Hát Đủ Chỗ, mới: ba bóng, chỉ một bóng in dấu chân), Thợ Cắt Băng (Vườn Tượng Vỡ, mới: cưa dài, quét chậm mà rộng), Bà Câu Bóng (Hồ Gương, mới: quăng dây câu kéo người, né ngang là hụt).
- **Boss đêm: Rồng Sương Trắng** (mới). Đập vỡ băng bám ở chân thì ngã, lúc đó đánh vào đầu.
- **Trùm: Nữ Hoàng Gương** (đã có luật và hình): lướt chém, biến mất, tách ba hình. Thêm một nét của map: cả đội từng dọn cặp trại nào thì bớt một bóng hầu lúc mở trận, tối đa ba.

### Cơ quan và sự kiện
- **Gương xoay:** đẩy gương cho tia sáng tới cửa. Có ba chỗ, lời giải lần nào cũng khác.
- **Cửa kẹt hai bờ:** sáu phòng ẩn (ba cặp), then của phòng này nằm ở phòng soi.
- **Băng treo:** đánh gãy cho rơi trúng quái, bóng tròn báo chỗ rơi.
- **Đảo Gương** (sự kiện, 60 giây): hai bờ đổi ánh sáng và độ mạnh cho nhau, báo trước 15 giây.
- **Đoàn xe trượt ma** (sự kiện): chạy dọc hồ, chặn được thì có rương.
- **Đêm diễn cuối** (sự kiện): giữ sân khấu Nhà Hát ba lượt quái.

### Đồ
- Vũ khí **Kiếm Cong**: khung giờ đỡ chuẩn rộng hơn.
- Đồ dùng **Đá Sưởi**: đặt xuống thành vùng hồi máu. **Bột Soi**: lộ tường giả trong 40 stud.
- Bùa **Mảnh Gương Nứt**: đỡ chuẩn trả lại một phần sát thương. Bùa **Bạn Soi** (mới): dùng cổng xong đòn đầu mạnh hơn.

### Phải vẽ
- 5 khung công trình, mỗi khung hai lớp vỏ, cộng Cung Gương và trại trên hồ.
- 24 cặp trại từ khoảng 8 khung, 30 cặp chỗ nhỏ.
- 7 quái mới, 3 boss nhỏ mới, Rồng Sương Trắng. Thêm lớp vỏ băng cho 3 con có luật sẵn.
- Cổng Gương, gương xoay, băng treo, rương đôi, 3 món đồ và 2 bùa.

### Rủi ro và cách đỡ
| Rủi ro | Cách đỡ |
|---|---|
| Hai nửa trông lặp nhau | Mỗi cặp khác dáng lúc nhìn xa (gãy và đứng), khác quái, khác đồ. Kiểm bằng ảnh đặt cạnh nhau trước khi vẽ chi tiết |
| Qua cổng mà đất chưa tải kịp | Tải trước, màn chuyển ngắn, đo trên máy yếu ngay lúc dựng khối thô |
| Bộ chống gian lận kéo người về | Qua cổng bằng đường dịch chuyển của máy chủ, giống lúc đưa người rơi vực về |
| Vòng sương chỉ còn một bờ, cổng thừa | Cổng khóa và báo rõ. Sân boss nào cũng về được bằng chân |
| Luật nhiều quá khó hiểu | Ngày 1 chỉ cần biết cổng. Trại soi và rương đôi hiện chữ ngắn lần đầu gặp |

## Hướng B: Thung Lũng Kim Giờ
- Map tròn như mặt đồng hồ, giữa là cây kim đá cao. Bóng kim quét hết vòng trong một ngày.
- Khu trong bóng: quái mạnh, rương tốt. Bản đồ vẽ sẵn bóng sẽ tới đâu, lúc nào.
- Khu gợi ý: sân mười hai cột, chợ đồng hồ nước, mộ người giữ giờ, lò đúc kim.
- Hay ở chỗ lên kế hoạch đường đi. Dở ở chỗ cây kim giữa map gợi lại Map 1, và luật chạy theo giờ gợi lại Map 3.

## Hướng C: Đèo Người Khổng Lồ Ngủ
- Ba người khổng lồ nằm vắt qua đèo tuyết, làng xây trên thân họ.
- Gõ chuông đánh thức một người: tay nhấc lên thành cầu, chân co lại mở hẻm. Mỗi trận một lần.
- Hoành tráng nhất. Khó nhất: đất động phải kiểm mọi thế nằm, và gần như không dùng lại được gì.

## Học từ đâu
**Mọi nguồn dưới đây em mới đọc qua bản tóm tắt của máy tìm kiếm, chưa mở bài gốc.** Chỉ lấy ý chung, không lấy tên, hình hay bố cục.

| Nguồn | Học gì | Không lấy |
|---|---|---|
| [A Link to the Past](https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_A_Link_to_the_Past), [Dark World](https://zeldawiki.wiki/wiki/Dark_World) | Hai thế giới gần cùng bố cục, khác lớp vỏ; đỡ công mà nhiều chỗ khám phá | Tên, hai map tách rời |
| [Effect and Cause](https://en.wikipedia.org/wiki/Effect_and_Cause), Titanfall 2 | Cùng một nơi, lúc đổ nát lúc còn nguyên. Tốn công nhất trong các màn của game đó, nên phải thử sớm | Đổi thời gian giữa trận |
| [Consecrated Snowfield](https://leveluptalk.com/news/facing-challenges-in-consecrated-snowfield/), Elden Ring | Bão che mắt làm người chơi lạc và bực: tránh. Ý kiến lẻ, không phải khảo sát | |
| [Bàn về màn băng](https://gamingbolt.com/15-annoying-ice-levels-in-games-that-should-be-avoided-at-all-costs) | Sàn trơn bị chê vì mất điều khiển: tránh | |
| [Vùng núi tuyết Nightreign](https://maxroll.gg/elden-ring-nightreign/guides/shifting-earth-events) | Vùng khó cho phần thưởng riêng ở điểm cao | Núi treo xích, rồng băng của họ |
| [RequestStreamAroundAsync](https://devforum.roblox.com/t/requeststreamaroundasync-timeout-not-documented/2963162) | Tải trước chỗ đến, không bảo đảm. Phải đọc lại trang chính thức trước khi viết mã | |

## Đã chốt
1. Hướng **A**: sếp chọn ngày 2026-12-31.
2. Bờ Gương khó hơn và đồ cao hơn: làm theo đề xuất, sếp chưa nói riêng, đổi được.
3. Cổng dùng được từ ngày 1: làm theo đề xuất, sếp chưa nói riêng, đổi được.
