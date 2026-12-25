# Sửa đồ họa Sương Âm (không cần đụng code)

Mọi hình nằm trong thư mục `art/`. Code chỉ tìm theo **tên**, nên cứ giữ đúng tên là sửa thoải mái.

| File | Là gì | Trong Studio nằm ở |
|---|---|---|
| `art/SanDau.rbxm` | Sân nhà thờ đổ | `Workspace > SanDau` |
| `art/KeGacChuong.rbxm` | Boss Kẻ Gác Chuông | `ReplicatedStorage > DoHoa > KeGacChuong` |
| `art/VuKhi.rbxm` | Vũ khí | `ReplicatedStorage > DoHoa > VuKhi` |
| `art/HieuUng.rbxm` | Hạt, tiếng động, vạch báo đòn | `ReplicatedStorage > DoHoa > HieuUng` |
| `art/AnhSang.rbxm` | Ánh sáng, sương, màu | `ReplicatedStorage > DoHoa > AnhSang` |
| `src/shared/Lang.luau` | Chữ trong game (Việt + Anh) | Sửa bằng Notepad, chỉ đổi chữ trong ngoặc kép |
| `src/shared/Theme.luau` | Màu giao diện | Sửa bằng Notepad, chỉ đổi số |
| `src/shared/Poses.luau` | Góc động tác | Sửa bằng Notepad, chỉ đổi số |

## Phong cách
Trung cổ u tối: nhà thờ đổ nát, giáp sắt gỉ, đồng xỉn, đá lạnh, sương mù, lửa than là màu ấm duy nhất. Tự vẽ, đừng chép hình từ game khác.

## Cách sửa
1. Chạy `tools/build.ps1`, mở `SuongAm.rbxlx` bằng Roblox Studio.
2. Sửa đúng món ở cột bên phải bảng trên.
3. Bấm chuột phải vào món đó, chọn **Save to File...**, lưu **đè** lên file cùng tên trong `art/`.
4. Chạy lại `tools/build.ps1`, mở lại place, bấm Play xem thử.

Chỉ Ctrl+S trong Studio thì **không ăn**, vì `SuongAm.rbxlx` được dựng lại từ `art/` mỗi lần build.

Hai người đừng sửa cùng một file `.rbxm` một lúc: file này không gộp được.

## Tên phải giữ

**SanDau**
- `TamSan`: tâm sân, đặt **đúng mặt sàn**. Boss đi lại trong bán kính 44 stud quanh điểm này, sàn phải phẳng.
- `DiemBoss`, `DiemNguoi`: chỗ boss và người chơi xuất hiện.
- Các khối `RaoVoHinh` chặn người chơi nhảy ra ngoài. Dời được, đừng xóa.

**KeGacChuong**: 7 Model `Than`, `Dau`, `TayTrai`, `TayPhai`, `ChanTrai`, `ChanPhai`, `Chuy`.
- Mỗi Model có khối tàng hình `Khop`: đó là **điểm xoay** (vai, cổ, hông, chỗ nắm chùy).
- Bên trong thêm bớt khối, thay bằng mesh gì cũng được. Không cần hàn, không cần Motor6D, code tự ráp.
- Chân chạm đất ở độ cao 0, mặt nhìn về phía **-Z**, cao khoảng 12 stud.
- Đòn đánh tính theo tầm cố định (chùy với tới khoảng 13 stud). Muốn đổi cỡ boss nhiều thì báo để chỉnh số.

**VuKhi**: `ChuyDai`, bên trong có khối `Cam` là chỗ tay nắm, thân vũ khí hướng lên trên.

**HieuUng**: `TrungDon`, `DoThuong`, `DoChuan`, `BaoDon`, `SongDat`, `NeBui`, `HoiMau`, `Choang`, `KetLieu`, `BossChet`, `VongSong`, `VachLao`.
- Mỗi cái là 1 khối, bên trong để `ParticleEmitter` và `Sound` tùy ý.
- Attribute `SoHat` trên ParticleEmitter = số hạt phun mỗi lần. Để `Enabled` tắt.
- `VongSong` (vòng sóng đất) và `VachLao` (vạch báo đòn lao): code tự đổi kích thước. Phải **dễ thấy**, đây là chỗ người chơi nhìn để né.

**AnhSang**: attribute `GioTrongNgay`, `DoSang`, `MauMoiTruong`. Atmosphere, Bloom, ColorCorrection để bên trong.

## Động tác (Poses.luau)
- `u = 0` bắt đầu, `u = 1` **đúng lúc trúng đòn**, `u = 2` xong. Đừng dời mốc `u = 1`.
- Góc tính bằng độ. Tay, chân: x dương là đưa ra trước. Thân, đầu, chùy: x âm là ngả ra trước.
- Xem ảnh các dáng không cần Studio: `tools/xem-anh.py` (dòng đầu file có lệnh).

## Khi có lỗi
- Thiếu tên: mở Output trong Studio, tìm dòng `[DO HOA]`, nó ghi thiếu gì ở file nào. Game vẫn chạy.
- Làm hỏng file: lấy bản cũ bằng `git checkout -- art/<tên file>`.
- Mesh, ảnh, tiếng tự tải lên phải thuộc tài khoản hoặc nhóm sở hữu game, không thì vào game sẽ không hiện.
- Chỉ dùng hình tự làm hoặc có quyền dùng.

`tools/tao-do-hoa-tho.mjs` chỉ tạo file còn thiếu, không ghi đè file đã có.
