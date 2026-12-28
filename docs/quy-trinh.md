# Quy trình làm một map

Ngày 2026-12-28. Áp dụng cho Map 2 trở đi, và mỗi khi sửa Map 1.
Hai luật quét là lời sếp dặn, **bắt buộc**. Bước ghi *(mới)* là học từ bên ngoài, đang đề xuất.

## Hai luật quét
1. **Quét nhỏ:** làm xong phần nào thì quét lại đúng phần đó, tìm lỗi và chỗ chưa ổn, sửa xong mới sang phần kế.
2. **Quét lớn:** xong hết map thì quét lại toàn bộ từ đầu tới cuối. Sau quét lớn mà thêm hay sửa gì thì quét lại phần đó và những phần nó chạm tới.

Bài kiểm báo đạt chưa chắc là đạt: ở Map 2, bài cũ báo 348/348 nhưng siết chặt lại thì lòi ra hơn chục lỗi. Vì vậy bài kiểm mới phải thử bằng một bản cố tình làm hỏng, xem có bắt được không.

## Các bước
| # | Bước | Xong khi |
|---|---|---|
| 1 | **Ý tưởng một trang:** map có một nét riêng gì, danh sách khu, quái, boss, cơ chế, món phải vẽ | Sếp gật |
| 2 | **Mặt bằng trên giấy** | Máy kiểm đạt, sếp chọn |
| 3 | **Khối thô** trong Studio, chưa vẽ đẹp | Đi hết map không kẹt |
| 4 | **Chơi thử trên khối thô** *(mới, đảo lên trước)*: thả quái, boss, rương, cơ chế bằng hình tạm | Một người chạy đủ một ngày và đánh được boss, sân đủ rộng, không bị lạc |
| 5 | **Góc mẫu** *(mới)*: vẽ đẹp hoàn chỉnh một khu, đo trên điện thoại thật | Sếp chốt hình, đạt mức nặng |
| 6 | **Vẽ chi tiết** từng khu theo góc mẫu, quét nhỏ sau mỗi khu | Hết khu |
| 7 | **Boss, quái, phòng ẩn, cơ chế bản thật**, quét nhỏ sau mỗi món | Hết đồ tạm, không thiếu món nào |
| 8 | **Khóa nội dung** *(mới)*: từ đây chỉ sửa, không thêm món mới | Danh sách bước 1 đã đủ |
| 9 | **Ánh sáng, tiếng, làm nhẹ** | Dưới mức nặng ở mọi góc |
| 10 | **Quét lớn** cả map | Hết lỗi nặng và vừa |
| 11 | **Người lạ chơi thử** *(mới)*: 3 tới 5 người chưa thấy map, mình ngồi nhìn, không chỉ | Lỗi chung của nhiều người đã sửa |
| 12 | **Gộp vào nhánh bản cuối**, ghi bàn giao | Bạn sếp lấy chạy được |

Bước 11 sửa nhiều thì quét lớn lại một lần rồi mới gộp.

## Quét những gì
- **Đi lại:** mọi đường cả hai chiều, chỗ kẹt, chỗ rơi khỏi map, chỗ nhảy lên được mà không nên.
- **Vật thể:** lơ lửng, đi xuyên qua, cắn vào nhau, chặn đường, sai cỡ.
- **Đánh nhau:** sân trống và rộng, máy quay không bị tường che, quái tới được người chơi.
- **Nội dung:** đủ số rương, chuông, trại, phòng ẩn; món nào cũng lấy được.
- **Nhìn:** chụp cùng một bộ góc lúc đang chơi, đủ ngày, đêm, mưa, so với ảnh lần trước.
- **Nặng:** tam giác và lượt vẽ dưới 720 nghìn / 585.
- **Mắt khác:** giao một người hoặc một phiên không dựng phần đó soi lại, vì người làm dễ bỏ qua lỗi của mình.

## Ghi lỗi
Mỗi lỗi một dòng: ở đâu, thấy gì, nặng/vừa/nhẹ, đã sửa chưa. Nặng là kẹt, rơi khỏi map, hỏng trận. Nặng và vừa phải sửa trước khi gộp; nhẹ thì được để lại nhưng phải ghi ra.

## Điện thoại thật
Máy giả lập không đo đúng bộ nhớ và độ nóng. Cần một máy Android yếu (RAM 2 tới 4 GB) làm chuẩn, chơi liền 10 tới 15 phút, xem hình có chậm dần không. Đo ở bước 5, 9 và 11.

## Học từ đâu
- [Quy trình của Bethesda khi làm Skyrim và Fallout 3](https://www.slideshare.net/slideshow/3-10gdc2014-iterativeleveldesignprocess/34994256): làm theo lượt (ý tưởng, bố cục, chơi được, đủ nội dung, đánh bóng). Quái, đồ rơi và đường đi của quái vào ở lượt chơi được, trước lượt làm đẹp; đừng lấy hình đẹp che lỗi bố cục.
- [The Level Design Book](https://book.leveldesignbook.com/process/overview): vẽ đẹp quá sớm thì lỗi thiết kế bị khóa lại, vì sửa là phải vẽ lại. [Phần chơi thử](https://book.leveldesignbook.com/process/blockout/playtesting): tự chơi mỗi ngày, xong mỗi giai đoạn nhờ người khác nhận xét.
- [Bao nhiêu người chơi thử là đủ](https://www.gamedeveloper.com/design/how-many-players-should-you-playtest-with-): 3 tới 5 người mỗi lượt rồi sửa và thử lại. Bài này nói chơi nhiều người thì cần đông hơn.
- [Roblox: thử trên máy thật](https://create.roblox.com/docs/performance-optimization/test-on-hardware): Android chiếm khoảng 65% người chơi của một game thường, trong đó khoảng 60% dùng máy 2 tới 4 GB RAM.
- [Unity và PlaySide, game KILL KNIGHT](https://unity.com/blog/how-playside-studios-built-kill-knight-visual-identity): làm riêng một mẫu hình hoàn chỉnh để chốt phong cách trước khi làm đại trà (mới đọc tóm tắt).
