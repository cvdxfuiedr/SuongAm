# Kế hoạch 6 map

> **Đổi 2027-01-01:** sếp chọn **Kinh Thành Cát Vùi** làm Map 5 (ý tưởng đã duyệt: [map5-y-tuong.md](map5-y-tuong.md), mặt bằng: [map5-mat-bang.md](map5-mat-bang.md)). **Mỏ Đáy Lửa dời thành Map 7**, để dành ([map7-y-tuong.md](map7-y-tuong.md)). Kế hoạch nay có bảy map, tên tệp giữ nguyên để không hỏng đường dẫn. Tài liệu khác ghi "Map 5" trước ngày này là nói Mỏ Đáy Lửa, trong đó có món 5 và 6 của [mon-hut-nguoi-choi.md](mon-hut-nguoi-choi.md) và cột Map 5 của [co-che-map.md](co-che-map.md).

Bản nháp 1, ngày 2026-12-26, do bên đồ họa đề xuất. **Chưa bàn với bên code.** Phong cách: [phong-cach-do-hoa.md](phong-cach-do-hoa.md). Cơ chế đang có: [co-che-game.md](co-che-game.md).

## Nguyên tắc
- **Học cơ chế, tự làm hình.** Cột "Học từ" chỉ ghi ý tưởng cách đánh hay cảm giác. Tên, dáng, bố cục, bộ chiêu cụ thể đều là của mình.
- **Dùng lại trước, thêm sau.** Mọi quái, boss đang có đều được chia về 7 map, không bỏ con nào.
- **Ưu tiên quái dùng kiểu đòn code đã có:** chém quạt, lao, bắn thẳng, thả vòng nổ, sóng tròn, giơ khiên gạt.
- Mỗi trận chơi **một map**, chọn ở sảnh.
- Mỗi map **3.600 x 3.600 stud** (đổi 2026-12-28; bản đầu là 2.400). Không để khoảng trống dài quá 20 giây chạy mà không có gì.

## Chia đều: mỗi map có gì
| Loại | Mỗi map | Đang có | Làm thêm |
|---|---|---|---|
| Quái thường | 4 | 6 | 18 |
| Boss nhỏ | 2 | 12 | 0 |
| Boss đêm và trùm riêng | 2 | 5 | 7 |
| Loại vũ khí mới | 1 | | 6 |
| Đồ dùng mới | 1 | | 6 |
| Bùa đặc biệt | 1 | | 6 |

Mỗi trận 3 đêm: boss đêm của map, một boss đêm mượn từ map khác, rồi trùm của map.

## Bảy map
| # | Tên | Nhìn là nhớ | Luật riêng | Màu chủ đạo | Cảm giác học từ |
|---|---|---|---|---|---|
| 1 | **Thành Chuông Câm** | Tháp chuông gãy đôi giữa thành | Kèn báo động gọi thêm lính | Xám đá, cờ đỏ sẫm | Lâu đài mở đầu của Elden Ring, phố thành của Dark Souls |
| 2 | **Rừng Tro Tàn** | Cây khổng lồ cháy dở | Tro rơi che tầm nhìn, quái giả làm cây | Nâu than, xanh rêu | Rừng mục của Nightreign |
| 3 | **Đầm Chuông Chìm** | Nhà thờ chìm nửa trong nước | Nước độc, phải đi cầu gỗ và mái nhà | Xanh lục xỉn, vàng úa | Các đầm độc của Dark Souls |
| 4 | **Thành Băng Gương** | Cung điện băng phản chiếu trăng | Sàn trơn, gương lộ lối giấu | Xanh lam lạnh, trắng | Thành phố đêm lạnh của Dark Souls 3, núi tuyết của Nightreign |
| 5 | **Kinh Thành Cát Vùi** | Tượng vua khổng lồ chìm nửa người trong cát | Sau đêm 1 bão cát đổi chỗ: phường đang lộ bị vùi, phường kia trồi lên | Vàng cát, xanh ngọc | Địa hình đổi của Nightreign |
| 6 | **Tu Viện Trên Mây** (ý tưởng chờ duyệt: [map6-y-tuong.md](map6-y-tuong.md)) | Các tháp treo nối nhau bằng cầu xích | Gió giật, bay dây giữa các tháp | Xanh xám, trắng, vàng nhạt | Thành trên cao của Dark Souls, đường mái nhà của Sekiro |
| 7 | **Mỏ Đáy Lửa** (để dành) | Hố xoáy nhiều tầng, lò rèn khổng lồ ở đáy | Càng xuống sâu đồ càng tốt, dung nham dâng | Đen, đỏ gạch | Miệng hố của Nightreign |

## Quái thường
Con đầu mỗi map là quái đang có.

| Map | Quái | Cách đánh | Học từ |
|---|---|---|---|
| 1 | Lính Đào Ngũ | đang có | |
| 1 | **Lính Khiên Tháp** | Khiên che kín phía trước, phải vòng ra sau hoặc đánh nặng | Lính khiên Dark Souls |
| 1 | **Kẻ Thổi Kèn** | Yếu, nhưng thổi xong thì lính quanh đó kéo tới. Hạ trước | Lính thổi kèn Elden Ring |
| 1 | **Quạ Chân Sắt** | Bổ nhào từ trên cao rồi bay lùi | Chim chiến Elden Ring |
| 2 | Chó Tro | đang có | |
| 2 | **Gốc Cây Rình** | Đứng im như cây, lại gần mới vồ | Quái phục kích Dark Souls |
| 2 | **Thợ Đốt Than** | Sắp chết thì phát nổ, có vòng báo | Quái tự nổ của dòng Souls |
| 2 | **Nai Sọ** | Lao thẳng rất nhanh, đâm vào cây thì choáng | Thú lao của Elden Ring |
| 3 | Xạ Thủ | đang có | |
| 3 | **Đỉa Bùn** | Trồi lên từ nước, đi theo bầy | Đầm lầy Dark Souls |
| 3 | **Kẻ Thổi Phi Tiêu** | Bắn xa gây độc, đứng trên cao | Xóm đầm Dark Souls |
| 3 | **Nấm Đi Bộ** | Chết để lại đám bào tử độc | Người nấm Dark Souls |
| 4 | Vệ Binh Lễ | đang có | |
| 4 | **Kiếm Sĩ Gương** | Gạt đòn nhẹ rồi trả đòn, phải dụ | Kiếm sĩ gạt đòn Sekiro |
| 4 | **Thầy Đèn Băng** | Thả vòng băng làm chậm | Pháp sư Elden Ring |
| 4 | **Tượng Canh** | Đứng im tới khi có người đi qua | Tượng đá sống của dòng Souls |
| 5 | Xạ Thủ | đang có, dùng chung với Map 3 | |
| 5 | **Lính Đất Nung, Kẻ Vùi Cát, Bọ Hung Xanh, Kẻ Thổi Sừng, Người Quấn Vải, Thợ Đào Trộm, Chó Rừng Mào Đỏ, Nữ Tế Cát** | xem [map5-y-tuong.md](map5-y-tuong.md) | |
| 6 | Hiệp Sĩ Sắt | đang có | |
| 6 | **Kẻ Đu Dây** | Lao hai lần liền, đánh từ mái xuống | Ninja Sekiro |
| 6 | **Quỷ Đá Mái Vòm** | Giả làm tượng nóc, rơi xuống nện sóng | Quỷ đá Dark Souls |
| 6 | **Tu Sĩ Dâng Nến** | Không đánh, làm đồng bọn mạnh lên. Hạ trước | Quái tiếp sức của dòng Souls |
| 7 | Kẻ Ném Vạc | đang có | |
| 7 | **Rương Đói** | Giả làm rương, nhìn kỹ thấy nắp thở | Rương giả Dark Souls |
| 7 | **Thợ Mỏ Da Đá** | Đòn nhẹ gần như vô hại, đòn nặng làm vỡ da | Thợ mỏ Elden Ring |
| 7 | **Bọ Pha Lê** | Chạy trốn, hạ được thì rơi đá mài | Thằn lằn pha lê Dark Souls |

## Boss nhỏ (đều đang có)
| Map | Hai con |
|---|---|
| 1 | Vị Vua Rỗng, Kỵ Sĩ Mất Ngựa |
| 2 | Sói Đầu Đàn Ba Sẹo, Mụ Phù Thủy Tro |
| 3 | Khổng Lồ Phủ Rêu, Kẻ Cầm Đèn Tang |
| 4 | Kẻ Săn Trong Sương, Kẻ Gác Quan Tài |
| 5 | Kẻ Nện Huyệt (mượn của Map 6) và năm con mới, xem [map5-y-tuong.md](map5-y-tuong.md) |
| 6 | Đại Tư Tế Tàn Lửa, Kẻ Nện Huyệt |
| 7 | Đồ Tể Hầm Rượu, Cai Ngục Kéo Xích |

## Boss đêm và trùm
| Map | Boss đêm | Trùm |
|---|---|---|
| 1 | Kẻ Gác Chuông | **Lão Tướng Ba Binh Khí** |
| 2 | Cổ Thụ Tro | **Chúa Nai Ba Bóng** |
| 3 | **Lão Lái Đò Chìm** | Mẹ Đầm Lầy |
| 4 | **Rồng Sương Trắng** | Nữ Hoàng Gương |
| 5 | **Bọ Hung Khiêng Trời** | **Vị Vua Không Được Chôn** |
| 6 | **Quan Cân Tội** | **Vị Chúa Trong Sương** |
| 7 | Cặp Chó Xích | **Kẻ Rèn Sao Rơi** |

| Boss mới | Điểm hay | Học từ |
|---|---|---|
| Lão Tướng Ba Binh Khí | Đấu tay đôi, đỡ chuẩn liên tục để phá thế. Mỗi pha đổi vũ khí: gươm, giáo, tay không vật ngã | Isshin, Genichiro (Sekiro), Godfrey (Elden Ring) |
| Chúa Nai Ba Bóng | Tách làm ba con chung thanh máu, mỗi con ép một người, rồi nhập lại tung đòn lớn | Gladius (Nightreign) |
| Lão Lái Đò Chìm | Ngã xuống tưởng xong, thứ sống trong xác lại điều khiển nó đánh kiểu khác hẳn | Guardian Ape (Sekiro) |
| Rồng Sương Trắng | Ẩn vào sương rồi quét hơi lạnh. Đập vỡ băng ở chân thì nó ngã | Caligo (Nightreign) và các trận rồng |
| Bọ Hung Khiêng Trời | Lăn cầu đá theo vạch, chui cát rồi trồi lên. Gãy thế lúc tựa cầu thì cầu đè chính nó | Tự nghĩ |
| Vị Vua Không Được Chôn | Mặt nạ đôi: mặt vàng đánh gần, mặt ngọc đánh xa, đổi mặt có chuông báo | Tự nghĩ |
| Kẻ Rèn Sao Rơi | Nửa trận bay mất, rơi xuống như sao băng, cả đội phải tản ra | Radahn (Elden Ring) |
| Quan Cân Tội | Trước trận đưa ra giao kèo: nhận sức mạnh, chịu một điều bất lợi | Libra (Nightreign) |
| Vị Chúa Trong Sương | Pha 1 giấu mình trong áo sương, pha 2 lộ hình và nhanh hẳn. Trùm khó nhất | Heolstor (Nightreign), Nameless King (Dark Souls 3) |

## Vật phẩm mới
> Đổi 2026-12-28: Đại Kiếm, Lưỡi Hái, Búa Rèn trùng vũ khí mới của `buoc-10`. Bản thay thế và danh sách vật phẩm dùng chung ở [co-che-map.md](co-che-map.md) mục 5.

| Map | Vũ khí, điểm riêng | Đồ dùng | Bùa đặc biệt |
|---|---|---|---|
| 1 | **Đại Kiếm**: chậm, vung nặng khó bị ngắt | **Tù Và**: gọi quái về một chỗ | **Huy Hiệu Lính Già**: đỡ chuẩn hồi thể lực |
| 2 | **Lưỡi Hái**: quét rộng, mạnh khi địch yếu máu | **Pháo Tép**: làm thú giật mình | **Răng Sói**: né sát đòn thì chạy nhanh |
| 3 | **Búa Xích**: vượt qua khiên | **Lọ Giải Độc** | **Vỏ Ốc Chìm**: đứng yên thì hồi máu chậm |
| 4 | **Kiếm Cong**: dễ đỡ chuẩn hơn | **Đá Sưởi**: vùng hồi máu cho cả đội | **Mảnh Gương Nứt**: đỡ chuẩn trả lại sát thương |
| 5 | **Quạt Sắt**: nhẹ nhanh, nặng đẩy lùi | **Vò Bọ Hung**: quái bị quấy, **Bình Nước Mát**: hồi thể lực cả đội | **Nửa Mặt Nạ**: đầy máu đánh mạnh, **Cát Trong Tay**: né sát đòn đánh mạnh |
| 6 | **Song Đao**: nhanh, nạp chiêu cuối mau | **Bom Khói**: quái mất dấu mình | **Lông Quạ**: thoát chết một lần mỗi ngày |
| 7 | **Búa Rèn**: phá thế cực mạnh | **Đá Nặng**: hút quái lại gần | **Than Hồng**: đòn kết liễu nổ lan |

## Sảnh chờ: Nhà Nguyện Trú Chuông
- Nhà nguyện còn nguyên duy nhất, ấm lửa than giữa vùng sương lạnh.
- **7 ô kính màu lớn**, mỗi ô một map. Hạ trùm map nào thì ô đó sáng lên.
- Bàn đá tròn ở giữa có bản đồ để chọn map.
- Giữ nguyên các mốc: `TamSanh`, `DiemVao`, `CongTran`, `LoKinh`, `NguoiRom`, `BiaDa`, `TuAo`.

---

# Map 1: Thành Chuông Câm

Một tòa thành thất thủ. Quả chuông báo động nứt vỡ, lính đào ngũ chiếm từng khu. Đi từ chân đồi tro, qua phố, lên tháp chuông.

## Khu vực
| Khu | Có gì | Độ khó |
|---|---|---|
| **Đồi Tro** (rìa) | Điểm bắt đầu, trại nhỏ, nhà nguyện | Dễ |
| **Phố Dưới** | Nhà đổ, ngõ hẹp, mái nhà đi được, lái buôn | Dễ, vừa |
| **Tường Thành** | Cổng chính, cổng phụ, cống ngầm. Quạ Chân Sắt trên tường | Vừa |
| **Sân Duyệt Binh** | Trại đông quân, Kỵ Sĩ Mất Ngựa, lò rèn | Khó |
| **Tháp Chuông Gãy** (giữa) | Nóc có Vị Vua Rỗng, rương tốt nhất. Thấy được từ mọi nơi | Rất khó |
| **Vùng ngoài** | Làng cháy, 2 cối xay, đồn canh, 15 trại, 3 nhà nguyện | Dễ tới vừa |

Map 3.600 x 3.600 stud. Số lượng dự kiến: 170-200 quái, 3 boss nhỏ trở lên, 38-45 rương, 12 trụ chuông, 4 nhà nguyện, 1 lò rèn, 5 lái buôn, 6 sân boss.

## Chống chán: mỗi trận một khác
| Thứ | Mỗi trận | Người chơi thấy gì |
|---|---|---|
| **Tình trạng thành** | 1 trong 3 | *Đang cháy*: vài dãy phố chặn lửa, nhiều đồ rơi. *Sương nuốt*: tầm nhìn ngắn, quái phục kích. *Nội loạn*: hai phe lính đánh lẫn nhau |
| **Đường vào** | 2 trong 3 mở | Cổng chính, cổng phụ, đoạn tường vỡ. Cái còn lại bị sập, phải tìm đường khác |
| **Rung chuông lớn** | 1 lần | Leo tới chuông, cả đội rung: được một phúc lành mạnh, đổi lại quái tinh nhuệ kéo tới |
| **Lệnh truy nã** | 1 con | Một quái thường hóa to, có tên riêng và một luật lạ. Hạ thì thưởng lớn |
| **Phòng bí mật** | 3 trong 6 | Sau tường giả, dưới giếng, trên mái, trong đoạn tháp đổ |
| **Nỏ lớn trên tường** | 3 cỗ | Người chơi dùng được, bắn quái dưới sân |
| **Đường mái nhà** | cố định | Đi tắt trên cao, tránh lính, có rương lẻ |
| **Cầu tháp đổ** | cố định | Nửa trên tháp chuông đổ nằm vắt qua phố, trèo lên được, thành lối tắt vào khu giữa |

## Phải vẽ
| # | Món | Ghi chú |
|---|---|---|
| 1 | Tháp Chuông Gãy | Hình nhận diện của map |
| 2 | Bộ tường thành: tường, tháp canh, cổng, cầu thang, đoạn vỡ | Ghép lại dùng nhiều lần |
| 3 | Bộ phố: 4 kiểu nhà đổ, mái đi được, giếng, xe, hàng rào | |
| 4 | Địa hình đồi tro, đường, cống ngầm | |
| 5 | Đồ trang trí: cờ rách, đuốc, thùng, giá vũ khí | |
| 6 | Lính Khiên Tháp, Kẻ Thổi Kèn, Quạ Chân Sắt | Dưới 28 khối mỗi con |
| 7 | Trùm Lão Tướng Ba Binh Khí và 2 vũ khí của ông ta | Cao khoảng 10 stud |
| 8 | Sân đấu của Lão Tướng | Phẳng, bán kính 44 stud |
| 9 | Đại Kiếm, Tù Và, Huy Hiệu Lính Già | |
| 10 | Ánh sáng riêng: cuối chiều lạnh | |

Tất cả là **file mới**, không ghi đè file nào trong `art/`:
`Map1_BanDo.rbxm`, `Map1_CongTrinh.rbxm`, `Map1_Quai.rbxm`, `Map1_Trum.rbxm`, `Map1_San.rbxm`, `Map1_VatPham.rbxm`, `Map1_AnhSang.rbxm`.

## Thứ tự làm
1. Khối thô cả map để chốt bố cục và cỡ.
2. Tháp Chuông Gãy và bộ tường thành.
3. Bộ phố, địa hình, ánh sáng.
4. Ba quái mới.
5. Lão Tướng và sân đấu.
6. Vật phẩm.

Sau mỗi bước đều gửi ảnh để duyệt.

## Cần bên code đồng ý
- Tài liệu cơ chế đang ghi **đừng vẽ trước khi chốt**: loại vũ khí mới, đổi địa hình cả vùng, thêm trùm.
- Code đang chạy theo một map duy nhất `BanDo`, cần cách chọn và nạp nhiều map.
- Map rộng 3.600 nên vòng sương phải nới theo. Số đề xuất, phóng 1,5 lần từ số đang chạy: `R.HALF` và `B.HALF` 1200 → **1800**, `R.R0` 1720 → **2580**, `R.R1` 660 → **990**, `R.R2` giữ **140** (sân boss làm vừa cỡ này). Ngày đang tính cho map 2.400, cần chạy thử xem có phải kéo dài hoặc cho chạy nhanh hơn không.
- Vị trí mọi điểm (trại, rương, sân boss, trụ chuông, chỗ xuất phát) nằm trong `tools/map1/bo-cuc.json`.
- Đặt `Workspace.ModelStreamingBehavior = Improved` để máy chỉ tải phần map ở gần.
- Mặt đất là Terrain thật: danh sách Include của các tia dò mặt đất phải có `workspace.Terrain`.
- Quái, boss, vũ khí, đồ dùng mới cần viết luật và cân bằng.
