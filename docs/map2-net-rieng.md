# Map 2 "Rừng Tro Tàn": nét riêng

Ngày 2026-12-28. Sếp đã duyệt hình Map 2 và giao: mỗi map có đặc điểm riêng, không chép Map 1, tự tham khảo rồi làm và báo cáo. **Hình, mốc và code đều đã xong, chạy trong game (30/12/2026).** Ảnh: `docs/anh-map2/07-net-rieng.jpg`. Con số vẫn chờ người thật chơi thử rồi mới chốt.

## Một câu
**Rừng còn đang cháy ngầm, và người chơi chọn dập hay để lửa cháy.** Map 1 là công thành: cổng, tường, tháp. Map 2 là đi săn: đọc rừng, chọn tầng đường, dụ thú vào bẫy.

## 1. Ba Mắt Than (luật chính của map)
Đầu ngọn mỗi rễ có một cục than sống to bằng căn nhà nhỏ. Ai tới cũng dập được: giữ nút 3 giây, một đợt quái của vùng đó kéo tới.

| Dập | Rừng đổi gì | Đổi lại |
|---|---|---|
| Mỗi mắt | Tro quanh rễ đó mỏng đi, thấy xa hơn, Thợ Đốt Than vùng đó thôi nổ | Quái đang rình quanh đó thức hết |
| Đủ ba mắt | Vỏ Cổ Thụ nứt ra, trong thân có **Nhựa Sống**: cả đội chọn một phúc lành | Tốn khoảng nửa ngày chạy đủ ba ngọn rễ |
| Không dập | Đêm boss giữ nguyên | Không mất gì. Không bắt buộc |

Một mình vẫn làm được từng mắt. Đặt ngoài vòng 140 stud của sân boss.

## 2. Cơ quan của rừng
| Món | Cách chạy | Số | Chỗ đặt |
|---|---|---|---|
| **Võng Dây Leo** | Dụ quái to hoặc boss ngoài map chạy vào là vướng 3 giây, dùng một lần | 8 | Rừng rêu, Vòng Rễ Trời, bãi Lợn Than |
| **Thân Cây Treo** | Chém dây, 0,8 giây sau thân cây quét ngang. Trúng cả quái lẫn người | 6 | Trại Săn, Bãi Cây Đổ, gần Rễ Đông và Rễ Nam |
| **Hố Lá** | Lá phủ khác màu, nhìn kỹ là thấy. Người rơi thì chậm và đau, quái rơi thì kẹt 4 giây | 10 | Quanh trại của Kẻ Gài Bẫy |
| **Rễ Khô** | Chém đứt là mở lối tắt từ rừng lên lưng rễ | 6 | Hai chỗ mỗi rễ |
| **Sàn Kéo Dây** | Kéo tay, đưa cả đội lên cao | 3 | Tổ Quạ, miệng lò lớn, chảng ba Cổ Thụ (mái Nhà Cưa không đứng được) |
| **Quạ Canh** | Đậu cành trên lưng rễ. Thấy người 1,5 giây thì kêu, quạ kéo tới. Bắn một phát là rơi | 9 | Ba con mỗi rễ |

Rễ Khô dùng lại thẻ `CoQuan_TuongNut`, Quạ Canh dùng lại `CoQuan_BaoDong`. Bốn món còn lại cần code mới.

## 3. Đồ: phần thưởng theo tầng đường
Giữ tổng 64 chỗ, nhưng không rải đều:

| Tầng | Rương | Vì sao |
|---|---|---|
| Lưng rễ | 6, toàn bậc 1 | Đường nhanh thì nghèo |
| Dưới rừng, trong trại | 28 bậc 1 | |
| Khu khó: Cổ Thụ, Nhà Cưa, Khe Than, Bãi Cây Đổ | 12 bậc 2, 4 bậc 3 | Vào chỗ mù thì giàu |
| Trên cao: Sọ Nai, Tổ Quạ, miệng lò, chảng ba | 4: 2 bậc 3 (Tổ Quạ, chảng ba), 2 bậc 2 (Sọ Nai, miệng lò) | Bốn chỗ leo, chỗ nào cũng có quà |
| **Tổ quạ treo trên cành** | 10 | Bắn hoặc ném cho rơi, ra đồ dùng một lần. Món riêng của map |

Trụ chuông: 20 xuống **16**, gạc sừng như hình đã duyệt, dồn về chân dốc lên rễ để chỗ lên cấp cũng là chỗ chọn tầng. Lái buôn: 8 xuống **5**, thêm **một lái buôn đi rong** trên lưng ba rễ.

## 4. Quái theo vùng
| Vùng | Quái chính | Cảm giác |
|---|---|---|
| Bắc, Rừng Sừng | Nai Sọ, Thợ Rừng Ném Rìu, Kẻ Gài Bẫy (thêm quạ canh trên rễ) | Trống, bị húc từ xa, phải nấp sau cây |
| Đông nam, rừng rêu | Gốc Cây Rình, Rết Rễ, Kẻ Gài Bẫy | Kín, đi chậm, nghi mọi gốc cây |
| Tây nam, than cháy | Thợ Đốt Than, Chó Tro, Rết Rễ | Dồn dập, phải giữ khoảng cách |

- **Gốc Cây Rình:** không đứng sát đường chính, và luôn có dấu hiệu: không phủ rêu, mắt than hé.
- **Nai Sọ:** húc trúng cây thì choáng 2 giây.
- **Thợ Đốt Than:** sắp chết thì nổ, có vòng báo. Đẩy vào nhóm quái khác thì chúng cùng dính.
- **Kẻ Gài Bẫy:** vừa lùi vừa thả bẫy, bẫy dính cả quái.
- Trại Nai Sọ luôn đúng 2 con nai, còn lại là Kẻ Gài Bẫy hoặc Thợ Rừng Ném Rìu.
- **Gấu Than:** một con ở tám trại rải khắp ba vùng, lưng cõng rương, hạ được là có đồ.
- **Rết Rễ:** nhỏ, đi bầy, chui từ khe rễ.
- **Thợ Rừng Ném Rìu:** đánh xa, phải nấp sau cây rồi áp sát.
- Mỗi trại 3 tới 5 con. Hai trại sát nhau không cùng loại quái chính.

## 5. Boss
| Chỗ | Boss | Nét riêng |
|---|---|---|
| Nhà Cưa | Mụ Phù Thủy Tro | đã có code, hình vẽ lại |
| Khe Than | Sói Đầu Đàn Ba Sẹo | đã có code, hình vẽ lại |
| Lưng Rễ Đông | **Bà Mối Tổ Quạ** (thêm) | gọi quạ, buộc tơ hồng; muốn đánh phải trèo lên rễ |
| Bãi Cây Đổ | **Lợn Than** | Húc thẳng, dụ húc tường nứt để mở phòng, húc võng thì vướng |
| Vòng Rễ Trời | **Thợ Săn Cụt Sừng** (mới, thay chỗ mượn) | Bắn cung gạc, đổi chỗ giữa các chân vòm, tự gài bẫy. Dụ hắn lùi vào bẫy của chính hắn |
| Lò Đôi | **Người Gánh Than** (mới, thay chỗ mượn) | Khổng lồ gánh hai sọt than. Phá sọt sau lưng thì than đổ, hắn yếu nhưng sân có lửa |
| Trùm riêng | **Chúa Nai Ba Bóng** | Tách ba con chung thanh máu, mỗi con ép một người. Đánh một mình thì hai bóng kia đứng ngoài, thay phiên vào |

## 6. Sự kiện riêng: Gió Đổi Chiều
Mỗi ngày một lần, báo trước 10 giây bằng tiếng rừng rít. Trong 45 giây, tro dồn xuống rừng: dưới rừng gần như không thấy gì, trên rễ quang nhưng quạ bay đầy. Đốm than quanh rương và võng sáng lên, nên ai dám ở lại dưới rừng thì tìm được đồ.

Hình, tiếng và nhịp đã làm trong script `ThoiTiet`, chờ server bấm giờ. Thêm hai pha nối sau để người ở lại dưới rừng được trả công: **Mưa Đen** 40 giây rửa tro, rồi **Trời Quang** 90 giây nhìn xa hơn.

Ngày thường mỗi vùng một kiểu trời: bắc tro trắng như tuyết, rừng rêu ẩm và nhỏ giọt, vùng than có đốm than và lốc tro. Chớp khô nằm trong mây khói, không có tia sét, khác Map 1.

## Học từ đâu
| Ý | Nguồn | Đổi khác thế nào |
|---|---|---|
| Ba Mắt Than | Dark Souls 3, dập ba ngọn lửa để mở cổng ([Farron Keep](https://darksouls3.wiki.fextralife.com/Farron+Keep)) | Không bắt buộc, dập thì rừng đổi |
| Leo cây lấy phúc lành | Nightreign, [Rotted Woods](https://www.method.gg/nightreign/elden-ring-nightreign-rotted-woods-shifting-earth-guide) | Phải dập đủ ba mắt |
| Rừng mù có kẻ rình | Dark Souls 2, [Shaded Woods](https://darksouls2.wiki.fextralife.com/Shaded+Woods) | Không tàng hình, luôn có dấu hiệu nhận ra |
| Võng dây leo, vật treo | Monster Hunter World ([bẫy môi trường](https://gamingbolt.com/?p=353480)) | Dính cả người lẫn quái |
| Bão qua thì trời dịu | Monster Hunter Wilds ([thời tiết đổi cuộc săn](https://progameguides.com/monster-hunter-wilds/weather-in-monster-hunter-wilds-will-make-each-hunt-unique/)) | Tro dồn, mưa đen, rồi quang |
| Chớp khô, lốc tro | [Cháy rừng tự tạo thời tiết](https://www.nationalgeographic.com/environment/article/pyrocumulonimbus-clouds-fire-tornadoes-how-wildfires-spawn-extreme-weather) | Chỉ để nhìn, không gây hại |
| Bị nhìn thấy là nguy | Elden Ring, [Abyssal Woods](https://escapistmagazine.com/how-to-avoid-being-seen-in-abyssal-woods-in-elden-ring-shadow-of-the-erdtree) | Chỉ là quạ kéo tới, không chết ngay |

Đọc qua tóm tắt tìm kiếm, chưa mở từng trang. Tổ quạ treo, Gió Đổi Chiều, rương theo tầng và hai boss mới là tự nghĩ.

## Thứ tự làm
1. Sửa xong 12 lỗi trong lần soi trước, siết bài kiểm.
2. Dựng hình và mốc: Mắt Than, cơ quan, tổ quạ, xếp lại rương, chuông, lái buôn.
3. Vẽ 4 quái, 4 boss.
4. Code: Mắt Than, bốn cơ quan mới, quái, boss, Gió Đổi Chiều.

Luật giữ nguyên: sân boss trống, đòn nào cũng báo trước, một mình vẫn chơi được, nhẹ đủ cho điện thoại. Màu cam dưới đất chỉ dành cho báo đòn.
