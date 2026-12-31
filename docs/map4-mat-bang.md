# Map 4: Thành Băng Gương, mặt bằng

Bản trên giấy ngày 2026-12-31. Khối thô: [map4-khoi-tho.md](map4-khoi-tho.md). Sếp đã xem ảnh và chọn hướng A. Ý tưởng: [map4-y-tuong.md](map4-y-tuong.md), hướng A. Cỡ 3.600 stud.

![Mặt bằng Map 4](anh-map4/01-mat-bang.png)

## Ý chính
- **Hồ Gương** chạy chéo từ tây nam lên đông bắc, là chỗ thấp nhất. Băng dày, đi được khắp nơi, không trơn.
- Hai bờ lên bậc thang như quyển sách mở: bờ hồ, bậc giữa, bậc đỉnh. Đứng bờ này nhìn thấy cả bờ kia.
- Nửa bắc là nửa nam lật qua hồ: 5 cặp khu, 3 cặp sân boss, 24 cặp trại, 3 cặp chỗ xuất phát, 3 cặp miếu.
- **Cung Gương** trên đảo giữa hồ là nơi hai bờ gặp nhau.
- **8 cặp Cổng Gương** (chấm nối trong ảnh). Vòng bằng chân từ cổng này sang cổng soi mất 40 tới 100 giây.
- Bốn **Khe Băng** cắt bậc giữa và bậc đỉnh, phải qua cầu hoặc vòng đầu khe.

**Đã chốt 2026-12-31:** Bờ Gương khó hơn và đồ cao hơn; Cổng Gương dùng được từ ngày 1.

## Độ cao
| Mặt | Cao |
|---|---|
| Khe Băng | -50, rơi vực |
| Hồ Gương | 0 |
| Bờ hồ, đảo Cung Gương | 12 |
| Bậc giữa | 40 |
| Bậc đỉnh | 72 |

## Nhìn từ trên khác ba map trước
| Map | Dáng |
|---|---|
| 1 | Thành có tường ở giữa |
| 2 | Ba rễ xoáy |
| 3 | Đê chữ S, năm lòng nước |
| 4 | Hai nửa soi nhau qua một dải băng chéo, bậc thang song song |

## Đã kiểm
Chạy `node tools/map4/mat-bang.mjs`. Kết quả: ĐẠT.

| Điều | Kết quả |
|---|---|
| Sáu sân boss phẳng, trống, bán kính 150, cách nhau từ 400 | Đạt |
| 174 điểm đi bộ tới được hết, không cần cổng | Đạt |
| Mỗi mặt đất đi tới được | 100% |
| Chỗ xa nhất trong vòng sương 1 về sân boss | 44 giây |
| Chỗ trống xa điểm gần nhất | 221 stud (cho phép 280) |
| Đoạn đường dài nhất không gặp gì | 180 stud (cho phép 560) |
| Đứng mép khe sang mép bên kia | vòng tối đa 342 stud (cho phép 700) |
| Hai bờ khớp nhau: vị trí, tên, độ cao, cầu dốc | Đạt |
| Đường nối thành một mạng, không đoạn rời | Đạt |

Mười bản cố tình làm hỏng (`--hong=`) đều bị bắt: `cau`, `doc`, `san`, `trai`, `dungdoc`, `lech`, `ten`, `cong`, `trong`, `duong`. Lần đầu bản `cau` lọt qua, nên đã thêm luật vòng khe và luật cầu phải đủ cặp.

## Chưa kiểm
- Mới là số trên giấy. Tầm nhìn, cảm giác leo bậc và tải khi qua cổng phải thử lúc dựng khối thô.
- Khu, trại và chỗ nhỏ mới là vị trí, chưa có hình bên trong.

## Khối thô phải chứng minh
1. **Hai bờ khác dáng khi nhìn xa.** Chụp năm cặp khu, mỗi cặp hai ảnh cùng góc, cùng khoảng cách, đặt cạnh nhau. Thêm một bộ ảnh xám, bỏ màu và ánh sáng: vẫn phải nhận ra bờ nào.
2. **Cổng Gương thử trước mọi thứ khác**, dựng xong đất và một cặp cổng là thử.
   - Thứ tự: gọi tải, **đợi có đất dưới chân ở đầu bên kia**, rồi mới đưa người sang. Trong lúc đợi người vẫn đứng bên này.
   - `RequestStreamAroundAsync` trả về chưa chắc đất đã có, nên phải dò đất thật. Quá thời gian chờ tối đa thì hủy, báo "Gương chưa mở được" và không tính thời gian chờ cổng.
   - Đừng chép cách của `toCamp` trong `src/server/Run.luau`: hàm đó gọi tải ngầm rồi đưa người tới ngay.
   - Đo cả 8 cặp, hai chiều, ở mức thường và mức máy yếu: thời gian đợi, số lần rơi xuyên đất (phải là 0), số lần quá giờ.
   - Bản cố tình hỏng: bỏ bước đợi, bài thử phải bắt được.
