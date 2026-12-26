# SƯƠNG ÂM (tên tạm): bản thiết kế

Bản nháp 1, ngày 2026-12-25. Trạng thái: **đã duyệt 2026-12-25**, bước 1 tới 5 đã code (bước 5 ở nhánh `buoc-5`), chờ đánh thử. Cùng ngày đổi bối cảnh từ dân gian Việt sang **trung cổ u tối** theo ý chủ dự án; tên trong bản này là tên tạm.

Game Roblox gốc của mình, thể loại co-op chạy bo đánh boss theo ván. Tên, nhân vật, bộ chiêu, boss, map, hình, nhạc và số liệu đều tự thiết kế. File [co-che-nightreign.md](D:/claucode%20pro/co-che-nightreign.md) chỉ dùng để tham khảo thể loại.

> **Đây là bản thiết kế gốc, có chỗ đã đổi khi làm.** Game đang chạy thế nào thì đọc [co-che-game.md](co-che-game.md).

## 1. Tóm tắt

- **Một câu:** 3 người lao vào vùng đất chìm trong sương, vừa farm vừa chạy sương, qua 2 đêm boss rồi hạ trùm cuối.
- **Bối cảnh:** trung cổ u tối, một vương quốc đã tàn, tháp chuông câm, nhà thờ đổ, sương nuốt dần mọi thứ. Chưa làm cốt truyện, chỉ cần không khí.
- **Dấu ấn riêng:** tiếng chuông. Chuông báo sương sắp thu, chuông là chỗ lên cấp, boss đầu cầm búa chuông.
- **Ngôn ngữ:** chữ trong game tự đổi Việt / Anh theo máy người chơi.
- **Người chơi:** 1-3 người mỗi trận, chơi được trên điện thoại và PC.
- **Độ dài:** khoảng 45 phút nếu đi hết trận (từ bước 9).
- **Vui ở đâu:** né đúng lúc, tranh thủ từng phút trước khi sương tới, mỗi ván ra một bộ đồ khác.

## 2. Một trận

| Chặng | Thời gian | Việc chính |
|---|---|---|
| Ngày 1 | 15 phút | Farm, lên cấp, nhặt đồ, sương thu 2 lần |
| Đêm 1 | ~3 phút | Boss đêm |
| Ngày 2 | 15 phút | Quái mạnh hơn, đồ xịn hơn |
| Đêm 2 | ~3 phút | Boss đêm khó hơn |
| Ngày 3 | ~2 phút | Mua đồ, chuẩn bị |
| Trùm cuối | ~5 phút | Trùm đã chọn từ sảnh |

Thắng hay thua đều có thưởng, đi càng xa càng nhiều.

## 3. Sương (bo)

| Phút trong ngày | Diễn biến |
|---|---|
| 0:00 | Map mở hết |
| 4:00 | Chuông báo, hiện vòng 1 |
| 4:30 - 7:30 | Thu về vòng 1 (khoảng 55% đường kính) |
| 10:30 | Chuông báo, hiện sân boss |
| 11:00 - 14:00 | Thu về sân boss |
| 15:00 | Boss đêm xuất hiện |

- Mất máu mỗi giây: 2% trong 15 giây đầu, 4% tới giây 30, sau đó 8%. Đứng lì khoảng 32 giây là gục.
- Vào lại vòng sáng thì tính lại từ đầu.
- Người chơi luôn thấy: mũi tên chỉ hướng an toàn, khoảng cách, đồng hồ, viền màn hình đổi màu.
- Vị trí 2 sân boss chọn ngẫu nhiên từ 6 điểm dựng sẵn.

## 4. Chiến đấu

Số khởi đầu, sẽ chỉnh sau khi đánh thử.

| Thông số | Giá trị |
|---|---|
| Máu nhân vật mẫu | 300 |
| Thể lực | 100, hồi 35/giây sau 0,6 giây nghỉ |
| Đòn nhẹ (chuỗi 3) | 20 / 20 / 30 sát thương, tốn 10 mỗi đòn |
| Đòn nặng | 55 sát thương, tốn 22 |
| Né | Tốn 20, dài 0,6 giây, bất tử 0,4 giây |
| Đỡ thường | Giảm 70% sát thương, tốn thể lực |
| Đỡ chuẩn | Bấm trong 0,2 giây trước đòn: không mất máu, trừ 20 điểm trụ của địch |
| Chạy nhanh | Ngoài giao tranh miễn phí, trong giao tranh tốn 8/giây |
| Bình máu | 3 bình, mỗi bình hồi 50%, uống mất 1,2 giây |

**Phá thế:** mỗi địch có điểm trụ. Đòn nhẹ trừ 5 / 5 / 8, đòn nặng trừ 15. Về 0 thì địch choáng 4 giây, đánh kết liễu gây 150. Điểm trụ hồi 4/giây sau 6 giây không bị đánh.

**Khóa mục tiêu:** 1 nút bật/tắt, vuốt để đổi. Trên điện thoại tự khóa con gần nhất khi bắt đầu đánh, tắt được trong cài đặt.

**Không có:** máu me, thân thể đứt lìa. Địch tan thành tro và tàn lửa.

## 5. Gục và cứu

- Gục: bò chậm, chờ cứu 20 giây. Trong trận boss không đếm giờ, cả đội cùng gục là thua.
- Cứu bằng cách **đánh vào đồng đội** để gọi hồn dậy. Dậy với 50% máu.

| Lần gục | Điểm cần đánh | Khoảng bao nhiêu đòn nhẹ |
|---|---|---|
| 1 | 60 | 6 |
| 2 | 120 | 12 |
| 3 trở lên | 220 | 22 |

- Đòn nhẹ cứu 10 điểm, đòn nặng 22. Ngừng đánh 4 giây thì điểm tụt dần.
- Rung Trụ Chuông thì xóa số lần gục.
- Chết hẳn: tụt 1 cấp, rơi hết Đốm Sáng tại chỗ. Quay lại nhặt được 1 lần.
- Chơi đơn: mỗi đêm tự dậy 1 lần.

## 6. Lên cấp và trang bị

- **Đốm Sáng** rơi từ quái, chia cho cả đội. Lên cấp ở Trụ Chuông, tối đa cấp 15.
- Giá từ cấp n lên n+1: `100 + 60 × n`. Tổng lên cấp 15 là 7.700.
- Mục tiêu nhịp: hết ngày 1 khoảng cấp 7 (cộng dồn 1.860), hết ngày 2 khoảng cấp 12 (5.060).
- Mỗi cấp tăng khoảng 7% máu và 6% sát thương.
- Mang **4 vũ khí** (ít hơn thể loại này thường có, để vừa màn điện thoại), 2 bùa, 3 đồ dùng.
- Vũ khí có 4 bậc: Sắt Gỉ, Thép, Bạc, Hắc Kim. Mở theo cấp 1 / 3 / 6 / 10.
- Mỗi vũ khí có 1 hiệu ứng phụ ngẫu nhiên, mang theo là có tác dụng.
- Hạ boss ngoài map: mỗi người chọn 1 trong 3 phần thưởng.

## 7. Nhân vật

Mỗi người có 1 nội tại, 1 kỹ năng, 1 chiêu cuối. Chiêu cuối nạp bằng cách đánh trúng, đỡ chuẩn và cứu người.

**Đợt đầu (4 người)**

| Nhân vật | Vai trò | Nội tại | Kỹ năng | Chiêu cuối |
|---|---|---|---|---|
| **Tiên Phong** | Chắn đòn | Đứng gần 2 địch trở lên thì khó bị ngắt đòn | *Quật*: ôm quật quái nhỏ, với boss thì trừ nhiều điểm trụ (12s) | *Vòng Khiên*: cắm khiên sắt quanh mình che cả đội 8s |
| **Thợ Săn** | Bắn xa | Bắn trúng từ xa 3 lần liền thì mũi thứ 4 xuyên | *Dây Bẫy*: căng dây giữa 2 mũi tên, địch chạy qua bị vấp (14s) | *Mưa Tên*: phủ tên một vùng 5s, đứng trong đó đồng đội đánh nhanh hơn |
| **Thợ Khắc Ấn** | Khống chế | Mỗi ấn đang đặt giúp hồi thể lực nhanh hơn | *Đặt Ấn*: khắc ấn Lửa, Gió hoặc Trói xuống đất, tối đa 3 ấn | *Kích Ấn*: nổ mọi ấn cùng lúc, ấn mọc lại ngay |
| **Kịch Sĩ** | Cơ động | Né sát đòn thì đòn kế mạnh hơn 40% | *Đổi Mặt Nạ*: mặt đỏ đánh mạnh, mặt trắng né rẻ (đổi mỗi 6s) | *Vở Cuối*: 3 bóng múa quanh địch, dụ đòn 6s |

**Đợt sau (4 người):** Thợ Rèn (nung nóng vũ khí đồng đội), Thầy Thuốc (ném lọ thuốc), Người Đưa Đò (mái chèo tạo sóng đẩy), Dũng Sĩ Đầu Bò (húc và nhảy bổ).

## 8. Map: Lũng Sương

*(Bản dự tính cũ. Map đang chạy: 2.400 × 2.400 stud, địa điểm và số lượng ở [co-che-game.md](co-che-game.md) mục 8.)*

Một thung lũng khoảng 1.200 × 1.200 stud, chia 5 vùng: đồng lúa hoang, rừng thông chết, làng bỏ hoang, đầm lầy, vách đá.

| Địa điểm | Số lượng | Phần thưởng |
|---|---|---|
| Trụ Chuông | 8 | Lên cấp, hồi bình, xóa phạt gục |
| Nhà nguyện | 3 | Thêm 1 bình máu (tối đa 6) |
| Trại lính đào ngũ | 6 | Đốm Sáng, vũ khí |
| Lò rèn | 2 | Đá mài để nâng bậc |
| Tháp ấn cổ | 2 | Câu đố ngắn, được sức mạnh |
| Xe hàng lái buôn | 1-2 | Mua bùa, đá mài, chìa khóa |
| Hầm mộ | 3 | Cần chìa, đánh boss nhỏ |
| Đại thánh đường | 1 | Giữa map, khó nhất, đồ xịn nhất |

- Địa hình cố định, loại địa điểm ở mỗi ô xáo lại theo từng trận (dùng mã seed để tái hiện khi sửa lỗi).
- Di chuyển: bật tường, cột gió hất lên cao, dây xích đu giữa các tháp. Rơi không mất máu.

**Sự kiện ngẫu nhiên (tối đa 1 lần mỗi trận):** đoàn xe tang ma đi ngang map, mưa tàn lửa rơi đồ, kẻ săn nhắm 1 người trong đội.

## 9. Boss

| Boss | Xuất hiện | Ý tưởng đánh |
|---|---|---|
| **Kẻ Gác Chuông** | Bản thử, đêm 1 | Hiệp sĩ giáp sắt, búa là quả chuông nứt, đòn chậm và rõ, dạy người chơi né và đỡ |
| **Cặp Chó Xích** | Đêm 1 | 2 con nối nhau bằng sợi xích, hạ 1 con thì con kia nổi điên |
| **Cổ Thụ Tro** | Đêm 2 | Cây cháy dở, rễ chia sân thành từng ô |
| **Mẹ Đầm Lầy** | Trùm cuối | Sân ngập dần, phải đổi chỗ đứng |
| **Nữ Hoàng Gương** | Trùm cuối | Phân thân, tìm con có bóng thật |

Tất cả là quái tự nghĩ ra, hình dáng tự vẽ.

### Kẻ Gác Chuông (boss bản thử)

2.400 máu, 100 điểm trụ. Mục tiêu: người mới thắng sau 3-6 lần thử, trận dài 2-3 phút.

| Đòn | Báo trước | Sát thương | Cách xử lý |
|---|---|---|---|
| Bổ búa | Giơ búa 0,9s | 78 | Né ngang hoặc đỡ chuẩn |
| Quét vòng | Xoay hông 0,7s | 55 | Né xuyên vào trong |
| Dậm chân | Nhấc chân 1,0s | 60, vòng lan ra | Nhảy hoặc né đúng nhịp |
| Lao vai | Cúi người 1,1s | 95 | Né sang bên, boss hở 1,5s |

Sát thương đã giảm so với nháp đầu: mô phỏng cho thấy né đúng 80% mà gần như không thắng nổi.

Còn 50% máu: chuông nứt vang lên, thêm đòn nối (quét rồi bổ), nhanh hơn 15%. Thời gian báo trước không bao giờ dưới 0,55 giây.

Máu boss theo số người: 1 người ×1, 2 người ×2,2, 3 người ×4,2 (mô phỏng: né đúng 70% thì thắng khoảng 74% và 81%. Nháp đầu ×1,8 / ×2,5 thì đội nào cũng thắng gần 100%).

## 10. Ngoài trận

- **Sảnh:** sân tu viện ban đêm, có chỗ chọn nhân vật, sân tập, bảng chọn trùm, chỗ ghép đội.
- **Mảnh Kính Màu:** thưởng cuối trận, 4 màu, mỗi viên 1-3 hiệu ứng. Mỗi nhân vật đeo 3 viên theo màu ô.
- **Tiền xu cổ:** mua khung kính và trang phục.
- **Độ khó thêm:** mở sau khi hạ một trùm lần đầu.
- **Kiếm tiền:** chỉ bán trang phục, hiệu ứng, tư thế. Không bán sức mạnh, không bán lượt hồi sinh.

## 11. Điện thoại

- Nút: Đánh (giữ để đánh nặng), Né, Đỡ, Kỹ năng, Chiêu cuối, Bình máu, Khóa mục tiêu. Tối đa 7 nút, mỗi nút từ 44 px.
- Đòn boss báo bằng **cả hình lẫn tiếng**, không chỉ dựa vào màu.
- Mục tiêu 30 khung/giây trên máy tầm trung, tối đa 25 quái hoạt động gần người chơi.

## 12. Kỹ thuật

- Dự án Rojo mới: `D:\RobloxGames\SuongAm`, tách `shared` / `server` / `client` như Hai Bàn Tay Trắng.
- **Hai place:** sảnh và trận. Mỗi đội vào một server riêng.
- **Server quyết định** sát thương, máu, điểm trụ, đồ rơi. Client chỉ gửi ý định.
- **Né và đỡ:** client diễn hoạt ảnh ngay, gửi thời điểm bấm. Server chấp nhận lệch theo độ trễ, tối đa 0,15 giây, và tự kiểm thể lực, hồi chiêu.
- Đòn boss chạy theo mốc giờ chung của server để mọi máy thấy cùng nhịp.
- Trước khi code phải đọc tài liệu Roblox mới về Server Authority và Input Action System, xem có thay được phần tự viết không.

**Dùng lại từ Hai Bàn Tay Trắng**
- Cách võ đài kiểm đòn: client gửi ý định, server chọn mục tiêu theo tầm và góc (`ArenaLogic`).
- Khung config thuần + test bằng luau, autotest Studio ẩn, quy trình Blender, map tách ra file `.rbxm`.
- Bài học đã ghi: đóng sẵn mô hình trong file game, không tải lúc mở server.

**Phải viết mới:** né, đỡ, thể lực, điểm trụ, khóa mục tiêu, AI boss, sương. Võ đài cũ không có mấy phần này.

## 13. Thứ tự làm

| Bước | Nội dung | Qua được khi |
|---|---|---|
| **1. Đánh boss** | Tiên Phong với đòn cơ bản, né, đỡ, Kẻ Gác Chuông, hình khối thô | Mày đánh thấy sướng tay, chơi được trên điện thoại, ổn ở độ trễ 150 ms |
| **2. Chạy sương** | Map thô 600 stud, sương thu, 3 loại quái, nhặt đồ, lên cấp | Chạy bo thấy căng mà không ức chế |
| **3. Co-op** | 3 người, gục và cứu, chỉnh máu theo số người | 3 người chơi hết 1 ngày không lỗi |
| **4. Một trận đủ** | 2 đêm, trùm cuối, thưởng, sảnh | Đi hết trận trong 30-35 phút |
| **5. Nội dung** | 4 nhân vật, 5 boss, Mảnh Kính Màu | Mỗi nhân vật chơi khác hẳn nhau |
| **6. Âm thanh, chống hack** | Nhạc, tiếng, chống dịch chuyển, chạy nhẹ. Hình do bạn của chủ dự án làm | Mọi tiếng tải được, không kéo oan người mạng trễ |
| **7. Chạy bo đáng hơn** | Hầm mộ (chìa khóa, boss nhỏ, chọn 1 trong 3), lò rèn + đá mài, 3 sự kiện ngẫu nhiên | Mỗi trận có lý do để đổi đường đi |
| **8. Sẵn sàng cho người lạ** | Hướng dẫn lần đầu, độ khó thêm, bảng cài đặt lưu lại, rớt mạng vào lại, công tắc tắt bảng thử | Người chưa biết gì tự chơi hết ngày 1 |

Bước 7 và 8 do Claude chia ngày 2026-12-26 từ phần còn thiếu của mục 6, 8, 10, 14, theo lời chủ dự án "làm bước 6 7 8". Chưa duyệt chi tiết. Không gồm: bán đồ, đăng game, 4 nhân vật đợt sau, map 1.200 stud.

Bước 1 chưa làm kỹ năng và chiêu cuối. Nếu đánh chưa vui thì dừng lại sửa, không làm tiếp bước 2.

Bước 2 (2026-12-25) đang để ngày 290 giây thay vì 10 phút cho dễ thử, và mới có 1 ngày + 1 đêm. Chưa có: chống hack dịch chuyển.

Bước 3 (2026-12-25): luật gục và cứu đúng mục 5, chi tiết ở `docs/hop-dong-buoc-3.md`. Rời game rồi vào lại cùng trận thì giữ cấp, đồ, máu. Mới test 2 người thật, chưa test đủ 3.

Bước 4 (2026-12-25): sảnh, 2 ngày + 3 đêm, trại nghỉ có lái buôn, 2 boss mới (Cổ Thụ Tro, Nữ Hoàng Gương), Xu Cổ và Mảnh Kính lưu lại sau trận. Chi tiết ở `docs/hop-dong-buoc-4.md`. Khác bản thiết kế: một trận khoảng 20 phút vì ngày vẫn để 290 giây; sảnh nằm chung server với trận; mới có 1 trùm cuối.

Bước 5 (2026-12-26): 4 nhân vật, Cặp Chó Xích (đêm 1), Mẹ Đầm Lầy (trùm cuối thứ hai), chọn trùm ở bia đá. Chi tiết ở `docs/hop-dong-buoc-5.md`. Kỹ năng bị chém ngắt trước khi ra thì chờ 1,5 giây là bấm lại được. Hình 4 nhân vật do bạn của chủ dự án làm, khung mẫu ở `art/mau/KhungNhanVat.rbxm`. Cân bằng mới dựa vào mô phỏng, chưa có người đánh thử.

Bước 7 (2026-12-26): hầm mộ khóa (chìa ở trại tinh anh, mở ra kẻ canh mộ), lò rèn và đá mài (nâng bậc vũ khí), 3 kẻ canh, 3 sự kiện trong ngày (đoàn xe tang, mưa tàn lửa, kẻ săn), mỗi trận nhiều nhất 1 sự kiện. Chi tiết ở `docs/hop-dong-buoc-7.md`. Người đang gục mà nằm trong tầm vẫn được chia thưởng. Rèn làm đêm 1 dễ hơn dự tính một chút, chờ chơi thật rồi mới chỉnh.

Bước 8 (2026-12-26): gợi ý ngắn cho người mới (làm được thì tự tắt, nhớ theo người), bảng cài đặt có lưu, độ khó Sương Đặc bậc 1-5 mở dần khi thắng, bảng DEV chỉ chủ game dùng được ngoài Studio. Chi tiết ở `docs/hop-dong-buoc-8.md`. Độ khó mới cân bằng bằng mô phỏng: Thợ Săn gặp Cổ Thụ Tro khó hơn hẳn các cặp khác.

Bước 9 (2026-12-26): map lớn 2.400 stud thay map 600 stud, ngày 15 phút, lâu đài giữa map có sân, hầm, nóc, địa điểm xáo theo seed của trận, boss ngoài map, đồ dùng, lái buôn ngoài map, chạy bứt, cột gió, dây gió, bản đồ to có cắm dấu. Số liệu map ở mục 8 là bản dự tính cũ, bản đúng ở `docs/hop-dong-buoc-9.md` và `docs/moc-buoc-9.md`. Chưa làm: đổi địa hình cả vùng, thêm loại vũ khí, thuộc tính, thêm nhân vật.

## 14. Rủi ro

- **Độ trễ:** né đúng mà vẫn trúng đòn là người chơi bỏ. Phải thử độ trễ giả ngay ở bước 1.
- **Trận dài:** 45 phút là dài với Roblox. Cần cho vào lại trận khi rớt mạng, và chia thưởng theo từng đêm.
- **Khối lượng hoạt ảnh:** mỗi boss cần 6-10 động tác. Làm xong 1 con mới tính tiếp.
- **Thiếu người ghép đội** lúc mới ra: phải chơi đơn được từ đầu.

## 15. Cần chốt

1. **Tên:** "Sương Âm" vẫn là tên tạm. Cần thêm tên tiếng Anh khi mở công khai.
2. **Độ dài ngày:** từ bước 9 là 15 phút (trước đó định 10 phút).
3. **Số vũ khí mang theo:** đang để 4 cho vừa màn điện thoại, thay vì 6.
