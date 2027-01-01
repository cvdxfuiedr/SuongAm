# Map 5: Kinh Thành Cát Vùi, mặt bằng

Bản trên giấy ngày 2027-01-01, **chờ sếp duyệt**. Chưa dựng khối. Ý tưởng đã duyệt: [map5-y-tuong.md](map5-y-tuong.md), hướng A. Cỡ 3.600 stud.

![Mặt bằng Map 5](anh-map5/mat-bang.png)

## Ý chính
- **Tượng vua** ở giữa, trên bệ cao 10, leo được từ mọi phía. Đồng Hồ Cát Lớn ở chân tượng.
- **Bốn phường** ở bốn góc, lòng thấp hơn mặt cát 24. Mỗi phường tám dốc, mỗi phía hai dốc rộng 30. Mỗi ngày đúng hai phường lộ.
- **Bốn phường khác dáng nhau:** Thợ Vàng vuông vức nhà to, Vũ Nữ tám cạnh quanh sân múa, Lăng Mộ dày mộ nhỏ, Kênh Ngọc dài theo hướng đông tây với nhà dẹt.
- **Sáu sân boss** nằm ngoài phường, mép sân cách chỗ đổi cát từ 155 stud.
- **Sáu Bãi Sâu** đã dời cho đều, góc nào của map cũng có. Đường lát đá đi vòng ngoài mọi bãi.
- **Chín gờ đá** chắn tầm nhìn và làm mốc, để sa mạc không phẳng lì.
- **Lăng Ngủ:** bốn khuôn cùng cỡ 64 x 64, cửa quay vào lòng phường, không nhà nào chắn.

## Độ cao
| Mặt | Cao |
|---|---|
| Bệ tượng vua | 10 |
| Mặt cát, sân boss, phường đang vùi | 0 |
| Đáy Giếng Bậc | -18, dốc thoải, lên được mọi phía |
| Lòng phường đang lộ | -24 |

## Nhìn từ trên khác bốn map trước
| Map | Dáng |
|---|---|
| 1 | Thành có tường ở giữa |
| 2 | Ba rễ xoáy |
| 3 | Đê chữ S, năm lòng nước |
| 4 | Hai nửa soi nhau qua dải băng chéo |
| 5 | Tượng ở giữa, bốn hố phố bốn góc, hai hố đổi chỗ sau đêm 1 |

## Đã kiểm trên giấy
Chạy `node tools/map5/mat-bang.mjs`: **ĐẠT**. Kiểm riêng cả sáu cặp phường lộ.

| Điều | Kết quả | Mức cho phép |
|---|---|---|
| Mọi khu, trại, rương, phòng ẩn, cửa lăng đi bộ tới được | Hết | Tất cả |
| Mặt đất đi tới được | 100 % | từ 97 % |
| Sáu sân boss phẳng, trống, bán kính 150 | Đạt | |
| Bãi trại bán kính 34, bãi boss 45 không vướng nhà, dốc | Đạt | |
| Chỗ trống xa điểm đáng ghé nhất | 11 giây chạy | 12 giây |
| Từ giữa phường chạy ra mặt cát, lâu nhất | 12,4 giây | 20 giây |
| Từ chỗ xa nhất trong vòng sương 1 về sân boss | 75 giây | 100 giây |
| Trong Bãi Sâu đi bộ tới đá, lâu nhất | 2,7 giây | 3,5 giây (sâu cần 4,2) |
| Đoạn đường dài nhất không gặp gì | 540 stud | 560 stud |
| Từ chỗ xuất phát tới Đồng Hồ Cát Lớn | 60 tới 73 giây | |
| Đồng hồ còn trong vòng sương 1 | khoảng 92 % số trận | |

Mười một bản cố tình làm hỏng (`--hong=`) đều bị bắt: `san`, `doc`, `lang`, `trai`, `trong`, `da`, `bai`, `duong`, `dungdoc`, `chan`, `noc`. Lần đầu bản `san` không báo đúng lỗi sân vì chỗ dời tới vẫn trống, nên đã đổi sang chỗ dời đụng bệ tượng.

## Cân bằng với vị trí thật
Chạy `node tools/map5/can-bang.mjs <thư mục chép> mat-bang.luau`, 720 trận mỗi ô. Số là sát thương lệch so với mức boss được cân, cho phép 12 %. Đã tính ba món mới theo phía xấu, không lật đồng hồ.

| Lối chơi | Đội | Đêm 1 | Đêm 2 | Trùm |
|---|---|---|---|---|
| Gặp đâu ghé đó | 1 người | +4 % | -1 % | -2 % |
| | 3 người | +7 % | +2 % | 0 % |
| Săn phường lộ | 1 người | +6 % | 0 % | -2 % |
| | 3 người | +8 % | +3 % | 0 % |
| Né hẳn phường | 1 người | -2 % | **-8 %** | -6 % |
| | 3 người | +1 % | -5 % | -4 % |

- Xấu nhất trong mọi cặp phường và mọi cách lật đồng hồ: -10 %. Cao nhất: +11 %, là đội hai người săn phường ở đêm 1.
- Nếu Sâu Cát không làm ai chậm thì ô cao nhất chạm đúng 12 %. Phải đo lại khi chơi thật.
- Trại gần chỗ xuất phát là trại dễ, càng xa càng khó.

## Chưa kiểm
- Mới là số trên giấy, **chưa ai chơi**. Mô phỏng chỉ trả lời "đủ đồ không", chưa trả lời "thắng được không".
- **Đổi cát giữa trận vẫn chưa thử trong game.**
- Nhà trong phường mới là khối hộp. Chưa có hình bên trong khu, đường leo lên tay tượng, tầng hai.
- Cồn cát thấp chưa vẽ vào đất, phải giữ dốc thoải để không đổi các số trên.

## Khối thô phải chứng minh
1. **Đổi cát, thử trước mọi thứ khác:** mười trận liền, máy chủ không khựng quá 0,1 giây mỗi lần ghi, bộ nhớ không phình. Không đạt thì sang nắp cát bằng khối.
2. Người máy đi hết đường ở cả sáu cặp phường. Không ai kẹt, không lún vào tường, mái.
3. Chụp bốn phường từ mặt cát, ảnh xám: vẫn phải nhận ra phường nào.
4. Đi bộ thoát Sâu Cát từ 20 chỗ trong mỗi bãi.
5. Đứng giữa phường nhìn lên: máy quay không kẹt vào vách cao 24.
