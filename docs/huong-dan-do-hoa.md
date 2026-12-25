# Sửa đồ họa Sương Âm (không cần đụng code)

Mọi hình nằm trong thư mục `art/`. Code chỉ tìm theo **tên**, nên cứ giữ đúng tên là sửa thoải mái.

| File | Là gì | Trong Studio nằm ở |
|---|---|---|
| `art/SanDau.rbxm` | Sân nhà thờ đổ | `Workspace > SanDau` |
| `art/KeGacChuong.rbxm` | Boss Kẻ Gác Chuông | `ReplicatedStorage > DoHoa > KeGacChuong` |
| `art/VuKhi.rbxm` | Vũ khí | `ReplicatedStorage > DoHoa > VuKhi` |
| `art/HieuUng.rbxm` | Hạt, tiếng động, vạch báo đòn | `ReplicatedStorage > DoHoa > HieuUng` |
| `art/AnhSang.rbxm` | Ánh sáng, sương, màu | `ReplicatedStorage > DoHoa > AnhSang` |
| `art/BanDo.rbxm` | Map chạy sương: mốc + cảnh | `Workspace > BanDo` |
| `art/Quai.rbxm` | 3 con quái | `ReplicatedStorage > DoHoa > Quai` |
| `art/VuKhiMoi.rbxm` | Gươm, rìu, giáo | `ReplicatedStorage > DoHoa > VuKhiMoi` |
| `art/DoVat.rbxm` | Trụ chuông, rương, túi, đồ rơi, nhà nguyện | `ReplicatedStorage > DoHoa > DoVat` |
| `art/Sanh.rbxm` | Sảnh chờ | `Workspace > Sanh` |
| `art/CoThuTro.rbxm` | Boss đêm 2, Cổ Thụ Tro | `ReplicatedStorage > DoHoa > CoThuTro` |
| `art/NuHoangGuong.rbxm` | Trùm cuối, Nữ Hoàng Gương | `ReplicatedStorage > DoHoa > NuHoangGuong` |
| `art/DoVatMoi.rbxm` | Xe hàng của lái buôn | `ReplicatedStorage > DoHoa > DoVatMoi` |
| `art/HieuUngMoi.rbxm` | Hạt, tiếng, vạch báo đòn của 2 boss mới | `ReplicatedStorage > DoHoa > HieuUngMoi` |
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

**HieuUng**: `TrungDon`, `DoThuong`, `DoChuan`, `BaoDon`, `SongDat`, `NeBui`, `HoiMau`, `Choang`, `KetLieu`, `BossChet`, `VongSong`, `VachLao`. Không bắt buộc (có thì game dùng, không có thì dùng hình tạm): `TuongSuong` (1 khối: một đoạn tường sương, gắn Beam/hạt vào), `ChuongBao` (tiếng chuông báo sương), `TanTro` (quái tan biến).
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

## Map và đồ của phần chạy sương

**BanDo** gồm 2 thư mục: `Moc` (khối tàng hình, game đọc) và `Hinh` (cảnh, sửa thoải mái).
- `Hinh` chia theo khu: `DatNen`, `NenSanBoss`, `RiaMap`, `GoCao`, `TuVien`, `TraiQuai`, `DongLua`, `RungThong`, `LangHoang`, `DamLay`, `XuatPhat`. Xóa cả khu rồi vẽ lại cũng được.
- Mốc phải giữ tên, dời tự do: `TamBanDo` (đừng dời), `SanBoss1-3`, `XuatPhat1-4`, `TruChuong1-5`, `NhaNguyen1-2`, `Trai1-8`, `Ruong1-14`. Khối đang trong suốt, chọn trong Explorer sẽ thấy khung.
- Mốc nằm **đúng mặt đất**. Mặt trước của mốc là hướng cửa nhà nguyện, mặt rương và trụ.
- `Trai`: attribute `Bac` (1-3, càng cao quái càng mạnh), `Linh`, `Cho`, `Xa` (số con mỗi loại), `TinhNhue` (có đội trưởng). `Ruong`: `Bac` 1-3. Dời trại thì dời luôn hình `TraiQuai > Trai` cùng số và rương cùng số (Ruong1-8).
- `SanBoss`: dời mốc thì dời luôn `NenSanBoss > Nen` cùng số (tâm lệch 10 stud về -Z). Vùng 160 × 150 phía trên nền phải **trống hoàn toàn**, vì game thả cả sân nhà thờ vào đó.
- Đất thật là 1 tấm ở y = 0. Đường mòn, mảng đất, nước là lớp mỏng tắt va chạm, mỗi lớp cách nhau 0,05 để khỏi nhấp nháy.
- Dốc đi được thì tối đa 35 độ. Chỗ trống giữa trại bán kính 14. `TuongVoHinh` chặn rìa map, đừng xóa.
- Đồ nhỏ nhớ tắt CanCollide, CanQuery, CastShadow. Cả map tối đa 1.100 khối, 25 đèn, đèn tắt Shadows.
- Trụ chuông, rương, nhà nguyện **không** đặt sẵn trong map: game tự nhân bản từ `DoVat` tới mốc.

**Quai**: ráp y như boss, mỗi bộ phận là 1 Model có khối `Khop` (điểm xoay). Nhìn về -Z, chân ở y = 0.
- `LinhDaoNgu`, `XaThu`: `Than`, `Dau`, `TayTrai`, `TayPhai`, `ChanTrai`, `ChanPhai`, `VuKhi`. Gươm vẽ dựng thẳng lên, nỏ vẽ nằm ngang mũi nhìn -Z.
- `ChoTro`: `Than`, `Dau`, `ChanTT` `ChanTP` (trước trái, phải), `ChanST` `ChanSP` (sau), `Duoi`.
- Tối đa 28 khối mỗi con (chưa tính `Khop`), vì trên màn có cả chục con.

**VuKhiMoi**: `GuomDai`, `RiuLon`, `GiaoDai`. Khối `Cam` là chỗ tay nắm, thân hướng lên trên.

**DoVat**: `TruChuong`, `Ruong`, `TuiSang`, `DoRoi`, `NhaNguyen`.
- Mỗi Model có khối tàng hình `Goc` ở đáy chính giữa và là PrimaryPart. Mặt trước là -Z.
- Nắp rương là Model `Nap` bên trong `Ruong`, có khối `Khop` ở bản lề. Game tự mở nắp.
- `TuiSang`, `DoRoi` được game cho lơ lửng, xoay và thêm cột sáng.

**Kiểm và xem ảnh, không cần mở Studio**
- `node tests/ban-do.mjs`: vài giây, đọc thẳng file trong `art/`. Báo thiếu mốc, chỗ kẹt, khối lơ lửng, mặt nhấp nháy, sân boss bị lấn. Sửa map xong nên chạy.
- `D:\tools\Blender\blender.exe -b -P tools/xem-anh-map.py`: dựng ảnh ra `tmp/map/`.
- `tools/tao-ban-do-tho.mjs` sinh bản thô, cũng không ghi đè file đã có. Cờ `--lam-lai BanDo` thì **ghi đè, mất hết đồ sửa tay**.

## Sảnh, boss mới (bước 4)

**Sanh** đặt ở (0, 0, -900), xa hẳn map. Có `Moc` (khối tàng hình, game đọc) và phần hình (sửa thoải mái).
- Mốc phải giữ tên: `TamSanh`, `DiemVao` (chỗ người chơi hiện ra), `CongTran` (tâm vòng cổng, bán kính 9), `LoKinh`, `NguoiRom`, `BiaDa`. Mốc nằm đúng mặt đất.
- `MatBia`: mặt trước là chỗ game viết kỷ lục. `ManSuong`: màn sương ở cổng, game tự cho mờ tỏ.
- Dời mốc hay thêm khối xong thì chạy `node tests/sanh.mjs`, nó báo chỗ nào chắn lối.

**CoThuTro** (cây cháy, gần như đứng một chỗ): `Goc`, `Than`, `Tan`, `TayTrai`, `CangTrai`, `TayPhai`, `CangPhai`.
**NuHoangGuong**: `Vay`, `Than`, `Dau`, `Vong`, `TayTrai`, `TayPhai`, `Guom`. Con này có lúc tách thành 3 hình, nên giữ ít khối.
- Ráp y như Kẻ Gác Chuông: mỗi bộ phận 1 Model, có khối `Khop` là điểm xoay, nhìn về -Z, chân ở y = 0.

**HieuUngMoi**: dấu báo đòn dưới đất (`VachBao`, `VongBao`, `VienBao`...), lửa, rễ, mảnh gương. Dấu báo phải **dễ thấy** vì người chơi nhìn vào đó để né. Tên đủ nằm ở `src/shared/ArtNames.luau`, mục `HIEU_UNG_MOI`.

**DoVatMoi**: `XeHang` của lái buôn, có khối `Goc` ở đáy như các món trong `DoVat`.
