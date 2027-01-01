# Mức đồ họa cho máy yếu

Người chơi bấm phím N (hoặc nút âm thanh), nút **Đồ họa**: Tự động, Nhẹ, Vừa, Đẹp. Mặc định là Tự động.

| | Nhẹ | Vừa | Đẹp |
|---|---|---|---|
| Đồ nhỏ ở xa (cỡ dưới 12 / 24 / 48 stud) | ẩn từ 90 / 140 / 240 stud | ẩn từ 150 / 260 / không | theo script xa gần của map |
| Đèn trang trí được sáng | 6 cái gần nhất | 16 | hết |
| Hạt mỗi phát hiệu ứng | 40% | 70% | đủ |
| Khói mù cỡ lớn phủ màn | tắt | tắt | bật |
| Ô mưa | bớt xen kẽ | đủ | đủ |
| Mây, quầng sáng, phản chiếu | tắt | bật | bật |

**Không bao giờ ẩn:** quái, boss, vòng báo đòn, đồ nhặt, vật to hơn 48 stud, đèn của cơ quan.

**Tự động:** điện thoại bắt đầu ở Vừa, máy tính ở Đẹp, ai tự kéo đồ họa Roblox xuống 1-3 thì bắt đầu ở Nhẹ. Dưới 27 khung/giây suốt 4 giây thì hạ một nấc; trên 52 suốt 25 giây thì thử lên một nấc, lên không nổi thì thôi hẳn. Trong Studio phần tự chỉnh tắt, muốn thử thì đặt `workspace:SetAttribute("MucHinhThu", true)`.

- Số và luật: `src/shared/MucHinhLogic.luau` (bài thử `tests/muc-hinh.spec.luau`). Bật tắt: `src/client/MucHinh.luau`.
- Bài Studio: `chayYeu` (Map 1), `chayMap2L`, `chayMap3L`.
- `StreamingMinRadius` hạ từ 192 còn 96: máy thiếu RAM được bỏ bớt phần map ở xa. 96 vừa đủ trọn một sân boss. `StreamingTargetRadius` giữ 400.

## Cho người vẽ map

- Tên thư mục `CoQuan`, `PhongAn`, `CoThu`, `NetRieng`, `Cau` được chừa ra, không ẩn hình, không tắt đèn bên trong. Thêm nhóm mới mà code phải bật tắt hay giấu đi thì báo để thêm vào `CHUA` trong `MucHinh.luau`.
- Ẩn bằng `LocalTransparencyModifier`, không đụng `Transparency`, nên không giẫm lên script `XaGan`.
- Script thời tiết chỉ nên chỉnh `Rate`, đừng chỉnh `Enabled` của chùm hạt: phần này dùng `Enabled`.
