# Cơ chế game Sương Âm (đọc một lượt là hiểu)

Viết cho người vẽ hình, làm tiếng, và cho Claude của người đó. Số liệu lấy từ code đang chạy (từ bước 9, 2026-12-26; bước 10 tới giờ chưa đổi số nào). File khác ghi khác số thì tin file này; file này khác code thì tin code.

Cách mở game, cách lưu hình, tên phải giữ: [huong-dan-do-hoa.md](huong-dan-do-hoa.md). Đọc file đó trước khi vẽ.

Giao diện vẽ ở `art/GiaoDien.rbxm` ([moc-giao-dien.md](moc-giao-dien.md)), động tác ở `art/DongTac.rbxm` ([moc-dong-tac.md](moc-dong-tac.md)).

## 1. Game là gì
- Co-op 1-3 người. Mỗi trận khoảng 45 phút: ban ngày chạy khắp map farm đồ trong lúc sương khép lại, ban đêm đánh boss. Qua 3 đêm là thắng.
- Luật bám theo thể loại Elden Ring Nightreign. Hình, tên, bố cục là của mình, không chép của game khác.
- **Phong cách: trung cổ u tối.** Nhà thờ đổ, giáp sắt gỉ, đồng xỉn, đá lạnh, sương mù. Lửa than là màu ấm duy nhất. Không làm kiểu Việt Nam. Không có cốt truyện.
- Chơi được trên PC, điện thoại, tay cầm. Chữ tự đổi Việt / Anh.

## 2. Một trận
Sảnh → **Ngày 1** (15 phút) → **Đêm 1** → chọn thưởng → **Ngày 2** (15 phút) → **Đêm 2** → chọn thưởng → **Trại nghỉ** (90 giây, mua đồ) → **Đêm 3: trùm cuối** → tổng kết, về sảnh.

| Đêm | Gặp ai |
|---|---|
| 1 | Kẻ Gác Chuông hoặc Cặp Chó Xích |
| 2 | Cổ Thụ Tro |
| 3 | Nữ Hoàng Gương, Mẹ Đầm Lầy, Vua Trong Sương hoặc Lão Tướng Ba Binh Khí (cả đội chọn ở bia đá trong sảnh, hoặc để ngẫu nhiên) |

**Sương trong một ngày**

| Phút | Diễn biến |
|---|---|
| 0:00 | Map mở hết |
| 4:00 | Chuông báo, bản đồ hiện vòng 1 |
| 4:30 - 7:30 | Sương thu về vòng 1 (bán kính 990 stud) |
| 10:30 | Chuông báo, hiện sân boss |
| 11:00 - 14:00 | Thu về quanh sân boss (bán kính 170 stud) |
| 15:00 | Đêm xuống, cả đội vào sân boss |

Đứng trong sương mất máu, càng lâu càng đau: đầy máu thì sống khoảng 97 giây. Vào lại vòng sáng thì tính lại từ đầu.

## 3. Đánh nhau
Máu gốc 300, thể lực 100. Đánh, né, đỡ đều tốn thể lực.

| Hành động | PC | Tay cầm | Cách hoạt động |
|---|---|---|---|
| Đánh nhẹ | Chuột trái | R1 | Chuỗi 3 đòn |
| Đánh nặng | V | R2 | Chậm, đau, trừ nhiều điểm trụ |
| Né | Shift trái | B | Bất tử 0,4 giây, lướt 14 stud. Giữ nút thì chạy nhanh |
| Đỡ | F | L1 | Giảm 70% sát thương. Bấm đúng lúc (0,2 giây) là đỡ chuẩn |
| Kỹ năng | C | Y | Mỗi nhân vật một chiêu, có hồi chiêu |
| Chiêu cuối | Z | L2 | Nạp đầy bằng cách đánh trúng, đỡ chuẩn, cứu bạn |
| Bình máu | R | D-pad lên | Hồi 50% máu. Mang 3 bình, tối đa 6 |
| Khóa mục tiêu | Q | R3 | |
| Đổi vũ khí | X | D-pad phải | Túi 4 vũ khí |
| Đồ dùng | 1-4 | D-pad trái | |
| Túi / bản đồ to / cài đặt | B / M / N | | |

- **Điểm trụ (phá thế):** đòn đánh trừ dần điểm trụ. Hết điểm thì địch choáng (boss đêm 4 giây), lúc đó tung được **đòn kết liễu**. Đỡ chuẩn cũng trừ 20 điểm.
- **Mọi đòn của địch đều báo trước**, ít nhất 0,5 giây: có dáng lấy đà và vạch sáng dưới đất. Người chơi nhìn dáng để né, nên **hình vẽ phải thấy rõ tay và vũ khí lúc lấy đà**.
- **Gục và cứu:** hết máu thì gục, bò được. Đồng đội **đánh vào người gục** để gọi dậy, gục nhiều lần thì cứu lâu hơn. Ban ngày chờ được 20 giây, ban đêm không đếm giờ. Chơi một mình thì mỗi đêm được tự dậy một lần.
- **Chết ban ngày:** mất 1 cấp, rơi hết Đốm Sáng thành một túi sáng tại chỗ, 4 giây sau sống lại. Quay lại nhặt được túi. Cả đội gục trong đêm thì thua trận.

## 4. Bốn nhân vật
Hình: `art/NhanVat.rbxm` (**chưa có, đang chờ vẽ**). Khung mẫu: `art/mau/KhungNhanVat.rbxm`. Hiệu ứng chiêu: `art/HieuUngNhanVat.rbxm`.

| Tên trong file | Tên, vai | Vũ khí đầu | Nội tại | Kỹ năng (hồi chiêu) | Chiêu cuối |
|---|---|---|---|---|---|
| `TienPhong` | Tiên Phong, chắn đòn. Máu +15%, chạy chậm hơn 4% | Chùy Dài | Giữa đám đông hoặc đang vung đòn nặng thì không bị ngắt | **Quật** (12 giây): vật ngã quái trước mặt | **Vòng Khiên**: cắm khiên sắt quanh mình 8 giây, ai đứng trong giảm 60% sát thương |
| `ThoSan` | Thợ Săn, bắn xa. Máu -8% | Gươm Dài | Địch ở xa thì nút Đánh thành bắn cung. Trúng xa 3 mũi thì mũi thứ 4 xuyên cả hàng | **Dây Bẫy** (14 giây): địch bước qua thì ngã, đi chậm | **Mưa Tên**: phủ tên một vùng 5 giây, đồng đội trong vùng đánh nhanh hơn |
| `ThoKhacAn` | Thợ Khắc Ấn, khống chế. Máu -5% | Giáo Dài | Mỗi ấn đang đặt giúp hồi thể lực nhanh hơn | **Đặt Ấn** (5 giây): lần lượt Lửa (đốt), Gió (hồi thể lực), Trói (làm chậm), tối đa 3 ấn | **Kích Ấn**: nổ mọi ấn cùng lúc, ấn mọc lại ngay |
| `KichSi` | Kịch Sĩ, cơ động. Máu -5%, né rẻ hơn 10% | Gươm Dài | Né sát đòn thì đòn kế mạnh hơn 40% | **Đổi Mặt Nạ** (6 giây): mặt đỏ đánh mạnh, mặt trắng né rẻ | **Vở Cuối**: 3 bóng múa quanh địch 6 giây, dụ hết đòn |

Vũ khí luôn cầm **tay phải**, đừng vẽ đồ che mất. Khối của Kịch Sĩ cũng dùng cho 3 bóng múa.

## 5. Vũ khí

| Tên trong file | Tên | Kiểu | Hình ở |
|---|---|---|---|
| `ChuyDai` | Chùy Dài | Vừa tay, đều đòn | `art/VuKhi.rbxm` |
| `GuomDai` | Gươm Dài | Nhanh, nhẹ, tầm ngắn | `art/VuKhiMoi.rbxm` |
| `RiuLon` | Rìu Lớn | Chậm, nặng, quét cả đám | `art/VuKhiMoi.rbxm` |
| `GiaoDai` | Giáo Dài | Tầm dài nhất, phải ngắm thẳng | `art/VuKhiMoi.rbxm` |
| `DaoGam` | Dao Găm | Nhanh nhất, phải áp sát, kết liễu đau hơn | `art/VuKhi10.rbxm` |
| `KiemBan` | Kiếm Bản | Kiếm to hai tay, tầm xa, quét rộng | `art/VuKhi10.rbxm` |
| `BuaTa` | Búa Tạ | Chậm, phá thế mạnh nhất | `art/VuKhi10.rbxm` |
| `LuoiHai` | Lưỡi Hái | Quét gần hết vòng, phá thế kém | `art/VuKhi10.rbxm` |

4 bậc: **Sắt Gỉ** (cấp 1), **Thép** (cấp 3), **Bạc** (cấp 6), **Hắc Kim** (cấp 10). Bậc cao đánh đau hơn 15% / 32% / 50% và có hiệu ứng phụ. Cầm đồ quá cấp thì bị yếu đi.

### Chất của vũ khí
Vũ khí nhặt được có thể mang **một** chất. Chất có màu riêng, dùng cho số sát thương, chấm trên bản đồ, hiệu ứng:

| Chất | Màu | Tác dụng |
|---|---|---|
| Lửa, Sét, Thánh | cam, vàng, trắng ngà | Trúng chỗ yếu thì đau hơn 25%, bị kháng thì giảm 20% |
| Máu | đỏ | Đánh liên tục đầy thanh thì địch mất cả mảng máu |
| Băng | xanh nhạt | Đầy thanh thì địch đóng băng, 8 giây chịu đau hơn 10% |
| Độc | xanh lá | Đầy thanh thì địch mất máu dần 12 giây |

- Trùm yếu gì thì ghi ở bia chọn trùm trong sảnh và dưới thanh máu trùm.
- Sáu chỗ có boss nhỏ mỗi nơi mang một chất, có chấm màu trên bản đồ. Đồ ở đó hay ra đúng chất đó. Vậy nên xem trùm yếu gì rồi mới chọn đường đi.
- Yếu, kháng của từng con: `src/shared/ChatLogic.luau`, bảng `DICH`. Vẽ boss thì nhìn bảng đó cho hợp (con yếu lửa đừng vẽ đang cháy).

## 6. Boss đêm
Mỗi con một file trong `art/`. Máu là lúc chơi 1 người, 2 người nhân khoảng 2,2-2,65, 3 người khoảng 3,85-4,9. Sân là vòng tròn bán kính 44 stud.

**Kẻ Gác Chuông** (`KeGacChuong`, đêm 1, 3.840 máu). Hiệp sĩ giáp sắt, vũ khí là quả chuông nứt. Chậm, rõ, dạy người chơi né. Còn 50% máu thì chuông nứt vang lên, đánh nhanh hơn.
- `BoChuy` bổ thẳng | `QuetVong` quét rộng, hay nối sang bổ | `DamChan` dậm ra sóng tròn | `LaoVai` húc vai chạy thẳng
- Hình vẽ lại nằm ở `art/Map1_Trum.rbxm`, cầm lưỡi hái treo chuông. Tầm đo theo mép lưỡi: `BoChuy` 16 stud (cũ 13), `QuetVong` 17 (cũ 12). Sát thương, máu, nhịp đòn giữ nguyên.
- **Gõ chuông** (game không nhắc, người chơi tự tìm): `BoChuy` vừa bổ xuống, lưỡi còn cắm đất thì đánh được quả chuông bên tay phải nó. Trúng đủ số lần thì chuông ngân, boss choáng. Số nằm ở `BossConfig.CHUONG`, đang là số tạm: 3 lần, choáng 2 giây, mỗi trận 2 lượt. Chỉ tính đòn cận chiến, tên của Thợ Săn chưa gõ được.

**Cặp Chó Xích** (`CapChoXich`, đêm 1, 3.200 máu chia đôi). Hai chó săn xích vào nhau, con đánh con rình. Hạ một con thì con kia nổi điên. Vẽ 1 con, game tự nhân đôi.
- `Ngoam`, `NgoamNua` đớp liền | `Vo` vồ | `GiatXich` giật căng sợi xích giữa hai con | `QuayXich` quay xích một vòng (chỉ khi còn một con)

**Cổ Thụ Tro** (`CoThuTro`, đêm 2, 7.644 máu). Cây cháy dở, gần như đứng một chỗ, giữ sân bằng rễ và lửa. Còn 50% máu thì đòn để lại lửa trên đất.
- `CanhQuat` quạt cành | `DapGoc` đập quanh gốc | `SongRe` sóng rễ tròn | `ReTroi` rễ chạy thành vạch | `TanLua` tàn lửa rơi thành vòng

**Quỷ Đá Gọi Bão** (`QuyDaBao`, đêm 2, 7.350 máu). Tượng quỷ có cánh trên nóc nhà thờ sống dậy. Bay lên biến mất rồi bổ nhào, gọi sét xuống. Yếu Lửa, kháng Sét. Còn 50% máu thì nhanh hơn, sét dày hơn.
- `Cao`, `CaoNguoc` cào liền | `BoNhao` bay mất rồi rơi xuống | `VoCanh` vỗ cánh ra sóng gió tròn | `GoiSet` sét rơi từng chỗ | `TiaSet` tia sét chạy thẳng | `LaoCanh` lao cánh

**Nữ Hoàng Gương** (`NuHoangGuong`, trùm cuối, 9.398 máu). Nhanh, lướt tới chém chuỗi, 3 pha (65% và 30% máu). Từ pha 2 tách thành 3 hình: **chỉ hình thật có bóng đen dưới chân**, đừng vẽ bóng giả vào thân.
- `ChemNgang`, `ChemNguoc`, `ChemBo` chuỗi chém | `ManhGuong` phóng mảnh gương | `LuotGuong` lướt thẳng | `HienHinh` biến mất rồi hiện ra chém | `TachHinh` tách hình | `VoGuong` hình giả vỡ

**Mẹ Đầm Lầy** (`MeDamLay`, trùm cuối, 9.652 máu). Chậm mà nặng tay, dâng nước thành vũng, càng lâu càng ít chỗ khô. 3 pha (65% và 30% máu).
- `QuatTay`, `VaNguoc` quật tay | `DapBun` đập quanh thân | `SongBun` sóng bùn | `PhunDoc` phun độc thành vạch | `DangNuoc` dâng vũng nước

**Vua Trong Sương** (`VuaSuong`, trùm cuối, 8.509 máu). Vua già khoác sương, kiếm dài. Vài nhát chém để lại **tiếng vọng**: hơn 1 giây sau, chỗ cũ tự chém thêm lần nữa, nên né xong phải bước hẳn ra. 3 pha (65% và 30% máu), pha cuối vọng hai lần. Yếu Thánh, kháng Sét, không đóng băng được.
- `ChemXuong` bổ thẳng (có vọng) | `QuetKiem`, `QuetNguoc` quét rộng | `CamKiem` cắm kiếm ra sóng tròn (có vọng) | `XeSuong` lưỡi sương chạy thẳng (có vọng) | `DamSuong` đâm lướt | `BuocSuong` tan vào sương rồi hiện ra chém

## 7. Quái và boss ban ngày
Máu là số gốc với 1 người. "Cao" là số code đang dùng (stud): vẽ lệch nhiều thì thanh máu và chỗ trúng đòn sẽ lệch theo.

| Tên trong file | Tên | Ở đâu | Cao | Máu | Cách đánh |
|---|---|---|---|---|---|
| **`art/Quai.rbxm`** | | | | | |
| `LinhDaoNgu` | Lính đào ngũ | Trại | 6 | 90 | Chém đơn, chém đôi. Đội trưởng là bản to 1,3 lần |
| `ChoTro` | Chó tro | Trại | 3,2 | 45 | Chạy nhanh, lao vào cắn |
| `XaThu` | Xạ thủ | Trại | 6 | 60 | Bắn nỏ, lại gần thì lùi |
| **`art/SuKien.rbxm`** | | | | | |
| `CanhMoBua` | Kẻ Nện Huyệt | Canh hầm mộ, boss nhỏ | 8,6 | 940 | Búa chậm, đòn rộng, húc vai |
| `CanhMoKiem` | Kẻ Gác Quan Tài | Canh hầm mộ, boss nhỏ | 7,6 | 790 | Chém chuỗi 3, biết gạt đòn nhẹ |
| `CanhMoDen` | Kẻ Cầm Đèn Tang | Canh hầm mộ, boss nhỏ | 8 | 900 | Giữ khoảng cách, thả lửa dưới chân |
| `KeSan` | Kẻ Săn Trong Sương | Sự kiện | 7,8 | 900 | Bám đúng 1 người, rất nhanh |
| **`art/QuaiMoi.rbxm`** | | | | | |
| `HiepSiSat` | Hiệp sĩ sắt | Sân lâu đài | 6,8 | 150 | Chậm, giơ khiên gạt đòn |
| `KeNemVac` | Kẻ ném vạc | Sân lâu đài | 8,2 | 230 | To xác, quăng vạc than |
| `VeBinhLe` | Vệ binh lễ | Sân lâu đài | 7 | 120 | Nhanh, giáo dài đâm xa |
| `KhongLoDa` | Khổng Lồ Phủ Rêu | Boss ngoài map | 12,5 | 2.050 | Rất chậm, nện đất, quăng đá |
| `SoiXam` | Sói Đầu Đàn Ba Sẹo | Boss ngoài map | 6,4 | 1.500 | Vồ liền 3 cú rồi thở dốc |
| `PhuThuyTro` | Mụ Phù Thủy Tro | Boss ngoài map | 8,4 | 1.750 | Bắn chùm 5 cầu lửa, mưa tro |
| `KySiGiao` | Kỵ Sĩ Mất Ngựa | Boss ngoài map | 8,6 | 1.550 | Lao giáo rất xa, quét vòng |
| `DoTe` | Đồ Tể Hầm Rượu | Hầm lâu đài, boss nhỏ | 8,8 | 1.600 | Áp sát chém móc 3 nhát |
| `CaiNgucXich` | Cai Ngục Kéo Xích | Hầm lâu đài, boss nhỏ | 8,4 | 1.750 | Quật xích rộng, sóng xích |
| `VuaGiaSat` | Vị Vua Rỗng | Nóc lâu đài | 10 | 2.400 | Giáp rỗng, chém chuỗi, lao, nện |
| `DaiTuTe` | Đại Tư Tế Tàn Lửa | Nóc lâu đài | 10 | 2.900 | Chùm 7 cầu lửa, mưa lửa, sóng |
| `BoDeoBua` | Bọ Đeo Bùa | 2-3 con, trốn trong map | 3 | 70 | Không đánh, thấy người là chạy |

## 8. Map
Map 1 "Thành Chuông Câm", 3.600 x 3.600 stud (đi được tới khoảng 1.717 từ tâm). Cả map **cố định**: đất là Terrain, nhà cửa ở `art/Map1_*.rbxm`, tọa độ mọi mốc ở `tools/map1/bo-cuc.json` (sinh ra `src/shared/Map1Data.luau`). Mỗi trận chỉ bốc: chỗ xuất phát (1 trong 6), 3 sân boss (trong 6), boss ngoài map đứng đâu.

Đất cao thấp: phố 0, nền tháp 39, nóc tháp 198, gò giá treo cổ 24, đáy mỏ đá -28.

| Địa điểm | Số lượng | Trong đó có gì |
|---|---|---|
| Tháp Chuông Gãy | 1, giữa map | Nền tháp trên phố, boss Vị Vua Rỗng trên nóc. Khuyên cấp 5 trở lên |
| Khu lớn có tên | 12 | Phố Dưới, Sân Duyệt Binh, Nghĩa Địa, Đồi Tro, Làng Cháy, Đồn Canh, Mỏ Đá Dang Dở, Gò Giá Treo Cổ, Trại Vây Thành, Cầu Dẫn Nước Gãy, Cầu Thu Phí |
| Chỗ nhỏ có tên | 29 | Miếu, trạm gác đổ, vòng đá, giếng khô... phóng to bản đồ mới hiện tên |
| Trại địch | 37 | Lính, chó, quạ; rương quanh đó |
| Boss nhỏ | 6 | Chọn 1 trong 3, mỗi chỗ mang một chất |
| Trụ Chuông | 20 | Lên cấp, hồi máu, đầy bình |
| Lái buôn | 8 | Bán đồ bằng Đốm Sáng |
| Nhà nguyện | 7, mỗi trận 3 cái dùng được (có trên bản đồ) | Thêm 1 bình máu, mỗi người 1 lần |
| Lò rèn | 1 | Dùng đá mài nâng bậc vũ khí |
| Rương | 64 | Không hiện trên bản đồ |

- **Lối tắt vào thành:** 3 chỗ, trong đó 2 cửa cài then: vòng vào trong rút then, hoặc tốn 1 chìa mở từ ngoài.
- **Cơ quan** ([hop-dong-co-quan.md](hop-dong-co-quan.md)): bẫy tên dưới phiến đá, cần gạt mở cổng Đồn Canh, tường nứt đập được, đèn trụ soi ra bẫy, lính canh thấy lâu là báo động, phòng ẩn sau tường giả.
- **Đi lại:** chạy, chạy bứt, bật tường trèo gờ cao tới khoảng 12 stud. Rơi không mất máu. Map này không có cột gió, dây gió, vực, hầm mộ khóa.
- **Trời:** chiều âm u, đặt ở mục `Lighting` của `default.project.json`. Vào khu, vào sương, đêm boss thì chồng thêm một lớp màu, không đổi giờ.
- Quái mạnh dần: chỗ chưa dọn trong ngày 1 thì ngày 2 mạnh lên một bậc.
- Ghép map, đổi mốc: [hop-dong-map1.md](hop-dong-map1.md), [ban-giao-map1.md](ban-giao-map1.md).

**Chuông lớn** (1 mỗi trận): đội tự rung, giữ 60 giây qua 3 đợt quái mạnh thì cả đội được bảng thưởng bậc cao, Đốm Sáng và đá mài.

**Sự kiện** (70% số trận có 1 cái, hình ở `art/SuKien.rbxm`): đoàn xe tang có lính hộ tống, mưa tàn lửa vừa né vừa nhặt đốm sáng, kẻ săn nhắm 1 người trong 60 giây.

## 9. Đồ và tiền

| Thứ | Để làm gì | Lấy ở đâu |
|---|---|---|
| Đốm Sáng | Lên cấp ở Trụ Chuông (tối đa cấp 15), mua đồ | Mọi thứ hạ được, rương |
| Bùa | Tăng chỉ số tới hết trận | Boss, bọ, kho bùa |
| Đá mài (tối đa 5) | Rèn vũ khí | Hầm mỏ, đội trưởng, lái buôn |
| Chìa (cả đội, tối đa 3) | Mở cửa lối tắt từ phía ngoài, rương khóa | Rương quý, đội trưởng |
| Đồ dùng (4 loại) | Xem dưới | Quái, thùng, rương, lái buôn |

- **Rương:** gỗ (`DoVat`), quý, lâu đài, kho (`DoVat9`: `RuongQuy`, `RuongLauDai`, `RuongKho`). Nhìn từ xa phải phân biệt được.
- **Đồ dùng** (`DoVat9`, tên `Du_...`): `theluc` Thuốc Thể Lực, `bom` Bom Lửa, `dao` Dao Ném, sáu lọ mỡ bôi vũ khí 30 giây, mỗi lọ một chất (`mo` lửa, `mo_set`, `mo_thanh`, `mo_mau`, `mo_bang`, `mo_doc`, dùng chung hình `Du_mo`), `bui` Bụi Sao, `suong` Bùa Trốn Sương, `hoisinh` Bùa Hồi Sinh. Hình này hiện luôn trong ô đồ trên màn hình.
- **Vật Tế** (đội giữ 1): boss ngoài map ngày 2 rơi. Dâng ở bàn thờ cạnh sân boss thì đêm đó boss mạnh hơn, thắng được thêm một món thưởng.
- Nhịp thường: hết ngày 1 khoảng cấp 7, hết ngày 2 khoảng cấp 12-13.

## 10. Sảnh và ngoài trận
Hình: `art/Sanh.rbxm`. Có cổng lên đường, giá áo đổi nhân vật, người rơm tập đánh, lò kính, bia đá.
- Hết trận nhận **Xu Cổ** và **Mảnh Kính Màu** (đỏ, lam, lục, vàng). Đeo tối đa 3 mảnh, mỗi mảnh tăng chút chỉ số.
- **Sương Đặc bậc 1-5:** độ khó thêm, mở dần khi thắng. Quái và boss trâu, đau hơn, thưởng nhiều hơn.

## 11. Vẽ cái gì thì nhớ gì
- Giữ đúng **tên** Model, bộ phận, khối `Khop` và `Goc`. Code tìm theo tên.
- Giữ **cỡ** gần bằng bản cũ. Muốn đổi cỡ boss hoặc quái thì báo bên code, vì tầm đánh tính theo cỡ.
- Mặt trước là **-Z**, chân ở **y = 0**.
- Nhân vật tối đa khoảng 60 khối, quái map lớn dưới 50 khối, để điện thoại chạy nổi.
- Mỗi file `.rbxm` một lúc chỉ một người sửa.

Chưa có trong game (đừng vẽ trước khi chốt): đổi địa hình cả vùng, 4 nhân vật đợt sau.

## Map 2, Rừng Tro Tàn (đang thử, số tạm)

Bật bằng `workspace.MapSo = 2`. Chi tiết và số: `docs/hop-dong-co-quan.md` mục 14, 15.

- Map 3.600 x 3.600 stud, không xáo công trình. Ba trong sáu sân boss được dùng mỗi trận, chỗ xuất phát bốc ngẫu nhiên.
- Quái riêng: Gốc Cây Rình, Nai Sọ, Thợ Đốt Than, Kẻ Gài Bẫy. Boss nhỏ: Lợn Than, Thợ Săn Cụt Sừng, Người Gánh Than. Boss đêm cuối: Chúa Nai Ba Bóng.
- Cơ quan riêng: Mắt Than, nhựa sống, vòng dây leo, thân cây treo, hố lá, sàn kéo dây, tổ quạ, hình quạ canh.
- Quái thêm: Thợ Rừng Ném Rìu, Rết Rễ. Boss nhỏ thêm: Gấu Than, Bà Mối Tổ Quạ.
- Gió Đổi Chiều: mỗi ngày một lần, tro dồn xuống chỗ thấp rồi mưa, rồi trời quang.
- Lái buôn đi rong trên lưng rễ, bán đồ hiếm. Ngày 1 rễ Nam, ngày 2 rễ Đông hoặc Tây. Lại gần thì ông đứng lại.
- Đoàn xe tang có hình và lính riêng của rừng.
- Đánh gãy nanh Lợn Than, gạc Thợ Săn Cụt Sừng thì mảnh văng ra đất.

## Map 3, Đầm Chuông Chìm (đang thử, số tạm)

Bật bằng `workspace.MapSo = 3`. Cách chơi thử: `docs/choi-thu-map3.md`. Hình: `docs/map3-mat-bang.md`, `docs/map3-quai-boss.md`.

- Nước lên xuống theo giờ (`src/shared/NuocLogic.luau`, `src/server/Nuoc.luau`): ngày 1 đầy, rút 7:20, dâng 10:30. Ngày 2 cạn, dâng 7:30, rút 9:30. Ngày 3 cạn. Trận ngắn sớm hơn ngày 1 là 90 giây.
- Bị ngập thì được đưa lên bờ, mất 15% máu, lặp lại trong 30 giây thì mất 30%. Quái trại dưới đáy cất đi, nước rút thì hiện lại.
- 48 trại. Quái riêng: Đỉa Bùn, Kẻ Thổi Phi Tiêu, Nấm Đi Bộ, Kẻ Giữ Cống, Người Chết Đuối, Cua Mang Mộ, Lính Chèo Thuyền. Dùng chung Xạ Thủ.
- Boss nhỏ: Khổng Lồ Phủ Rêu, Kẻ Cầm Đèn Tang (hình mới, đòn cũ), Mụ Lưới Chìm, Cá Nuốt Chuông, Cặp Thợ Lặn (`M.CAP`: hai con chung một chỗ canh, thưởng khi hạ đủ).
- Boss đêm: đêm 1 dùng danh sách chung, đêm 2 Lão Lái Đò Chìm (`LaoLaiDoChim`, đổi dạng ở nửa máu, có đòn kéo người), đêm 3 Mẹ Đầm Lầy theo cỡ hình mới (`B.toRa`, chỉ đổi khi ở Map 3).
