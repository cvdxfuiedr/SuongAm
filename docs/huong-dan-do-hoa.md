# Sửa đồ họa Sương Âm (không cần đụng code)

Mọi hình nằm trong thư mục `art/`. Code chỉ tìm theo **tên**, nên cứ giữ đúng tên là sửa thoải mái.

Chưa biết game chơi thế nào thì đọc [co-che-game.md](co-che-game.md) trước.

| File | Là gì | Trong Studio nằm ở |
|---|---|---|
| `art/SanDau.rbxm` | Sân nhà thờ đổ | `Workspace > SanDau` |
| `art/KeGacChuong.rbxm` | Boss Kẻ Gác Chuông | `ReplicatedStorage > DoHoa > KeGacChuong` |
| `art/VuKhi.rbxm` | Vũ khí | `ReplicatedStorage > DoHoa > VuKhi` |
| `art/HieuUng.rbxm` | Hạt, tiếng động, vạch báo đòn | `ReplicatedStorage > DoHoa > HieuUng` |
| `art/AnhSang.rbxm` | Ánh sáng, sương, màu | `ReplicatedStorage > DoHoa > AnhSang` |
| `art/BanDoLon.rbxm` | Map lớn: mốc cố định, địa hình, lâu đài | `Workspace > BanDo` |
| `art/CongTrinh.rbxm` | Các công trình bốc ngẫu nhiên mỗi trận (trại, pháo đài, phế tích...), mỗi kiểu 1 Model | `ReplicatedStorage > DoHoa > CongTrinh` |
| `art/BanDo.rbxm` | Map nhỏ cũ, từ bước 9 game không dùng nữa | |
| `art/Quai.rbxm` | 3 con quái | `ReplicatedStorage > DoHoa > Quai` |
| `art/VuKhiMoi.rbxm` | Gươm, rìu, giáo | `ReplicatedStorage > DoHoa > VuKhiMoi` |
| `art/VuKhi10.rbxm` | Dao găm, kiếm bản, búa tạ, lưỡi hái (bước 10) | `ReplicatedStorage > DoHoa > VuKhi10` |
| `art/DoVat.rbxm` | Trụ chuông, rương, túi, đồ rơi, nhà nguyện | `ReplicatedStorage > DoHoa > DoVat` |
| `art/Sanh.rbxm` | Sảnh chờ | `Workspace > Sanh` |
| `art/CoThuTro.rbxm` | Boss đêm 2, Cổ Thụ Tro | `ReplicatedStorage > DoHoa > CoThuTro` |
| `art/NuHoangGuong.rbxm` | Trùm cuối, Nữ Hoàng Gương | `ReplicatedStorage > DoHoa > NuHoangGuong` |
| `art/DoVatMoi.rbxm` | Xe hàng của lái buôn | `ReplicatedStorage > DoHoa > DoVatMoi` |
| `art/HieuUngMoi.rbxm` | Hạt, tiếng, vạch báo đòn của 2 boss mới | `ReplicatedStorage > DoHoa > HieuUngMoi` |
| `art/CapChoXich.rbxm` | Boss đêm 1, Cặp Chó Xích (vẽ 1 con, game nhân đôi) | `ReplicatedStorage > DoHoa > CapChoXich` |
| `art/MeDamLay.rbxm` | Trùm cuối thứ hai, Mẹ Đầm Lầy | `ReplicatedStorage > DoHoa > MeDamLay` |
| `art/QuyDaBao.rbxm` | Boss đêm 2 thứ hai, Quỷ Đá Gọi Bão (bước 10) | `ReplicatedStorage > DoHoa > QuyDaBao` |
| `art/VuaSuong.rbxm` | Trùm cuối thứ ba, Vua Trong Sương (bước 10) | `ReplicatedStorage > DoHoa > VuaSuong` |
| `art/HieuUng10.rbxm` | Sét, gió, lưỡi sương, tiếng vọng, hạt máu / băng / độc (bước 10) | `ReplicatedStorage > DoHoa > HieuUng10` |
| `art/HieuUngBoss.rbxm` | Xích, nước, bùn của 2 boss trên | `ReplicatedStorage > DoHoa > HieuUngBoss` |
| `art/NhanVat.rbxm` | Bộ đồ 4 nhân vật (dựng bằng `tools/map1/nhan-vat.luau`) | `ReplicatedStorage > DoHoa > NhanVat` |
| `art/HieuUngNhanVat.rbxm` | Khiên, tên, dấu ấn, hạt và tiếng của kỹ năng | `ReplicatedStorage > DoHoa > HieuUngNhanVat` |
| `art/AmThanh.rbxm` | Nhạc nền và mọi tiếng | `ReplicatedStorage > DoHoa > AmThanh` |
| `art/DiaDiem.rbxm` | Hầm mộ, lò rèn, chìa khóa, đá mài | `ReplicatedStorage > DoHoa > DiaDiem` |
| `art/SuKien.rbxm` | 3 kẻ canh mộ, kẻ săn, xe tang, sao rơi, đốm lửa | `ReplicatedStorage > DoHoa > SuKien` |
| `art/QuaiMoi.rbxm` | 12 quái và boss của map lớn (bước 9) | `ReplicatedStorage > DoHoa > QuaiMoi` |
| `art/DoVat9.rbxm` | Rương mới, thùng, quặng, giá vũ khí, lái buôn, ấn, cửa tháp, đồ dùng (bước 9) | `ReplicatedStorage > DoHoa > DoVat9` |
| `art/GiaoDien.rbxm` | **Giao diện**: nút, thanh máu, bảng, icon. Cách làm: [moc-giao-dien.md](moc-giao-dien.md) | `ReplicatedStorage > DoHoa > GiaoDien` |
| `art/DongTac.rbxm` | **Động tác** của người, quái, boss, diễn bằng Animation Editor. Cách làm: [moc-dong-tac.md](moc-dong-tac.md) | `ReplicatedStorage > DoHoa > DongTac` |
| `art/mau/KhungDongTac.rbxm`, `KhungDongTac10.rbxm` | Khung mẫu để diễn động tác, game không đọc. Bản 10 là 4 vũ khí và 2 trùm mới | |
| `src/shared/MobPoses.luau` | Góc động tác của quái | Sửa bằng Notepad, chỉ đổi số |
| `src/shared/Lang.luau` | Chữ trong game (Việt + Anh) | Sửa bằng Notepad, chỉ đổi chữ trong ngoặc kép |
| `src/shared/Theme.luau` | Màu giao diện | Sửa bằng Notepad, chỉ đổi số |
| `src/shared/Poses.luau` | Góc động tác | Sửa bằng Notepad, chỉ đổi số |

## Phong cách
Trung cổ u tối: nhà thờ đổ nát, giáp sắt gỉ, đồng xỉn, đá lạnh, sương mù, lửa than là màu ấm duy nhất. Tự vẽ, đừng chép hình từ game khác.

## Lần đầu trên máy mới
1. Lấy nhánh `buoc-10` (mới nhất): `git clone -b buoc-10 https://github.com/cvdxfuiedr/SuongAm.git`. Đã có sẵn bản cũ thì chạy `git fetch` rồi `git switch buoc-10`. Không dùng git thì ở trang GitHub chọn nhánh `buoc-10` trước, rồi bấm Code > Download ZIP.
2. Tải `rojo-7.7.1-windows-x86_64.zip` ở https://github.com/rojo-rbx/rojo/releases/tag/v7.7.1, lấy `rojo.exe` bỏ vào thư mục `tools/bin` (chưa có thì tạo).
3. Bấm đúp `dung-game.cmd`: nó dựng game rồi mở Studio.

Các lệnh `node tests/...`, `node tools/...` và `tools/build.ps1` ở dưới cần công cụ ở `D:\tools` trên máy viết code. Không có thì bỏ qua, đẩy file lên để bên code kiểm.

Sửa xong thì đẩy lên: `git pull`, rồi `git add art docs/am-thanh.md`, `git commit -m "sửa boss ..."`, `git push`.

## Cách sửa
1. Bấm đúp `dung-game.cmd`, Studio tự mở `SuongAm.rbxlx`.
2. Sửa đúng món ở cột bên phải bảng trên.
3. Bấm chuột phải vào món đó, chọn **Save to File...**, lưu **đè** lên file cùng tên trong `art/`.
4. Đóng Studio, bấm đúp lại `dung-game.cmd`, bấm Play xem thử.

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

## Hình của map nào chỉ gửi cho map đó

Lúc chơi, server cất hình quái, boss mà map đang mở không dùng (`src/server/KhoHinh.luau`, luật ở `src/shared/KhoHinhLogic.luau`), để máy người chơi khỏi tải hình của hai map kia. Người vẽ không phải làm gì thêm:

- Quái đọc từ mốc map (`Loai`, `Quai1`...), đổi quái trên mốc thì danh sách tự đổi theo.
- Hai file có cùng tên con thì bản vẽ lại (`Map1_*`, `Map2_*`, `Map3_*`) thắng, bản cũ bị cất.
- Món lẻ (bẫy, rìu ném, lưới...) đặt trong `Map2_*`, `Map3_*` thì chỉ map đó có. Món mà map nào cũng dùng thì đặt ở file chung.
- Output hiện `[KHO HINH] trả lại hình X`: con X bị gọi ra mà danh sách chưa có. Game vẫn hiện đúng hình, nhưng báo bên code để thêm vào.
- Đo độ nặng: `tools\autotest.ps1 -Phan chayNhe` (Map 1), `chayMap2Y`, `chayMap3Y`.

## Khi có lỗi
- Thiếu tên: mở Output trong Studio, tìm dòng `[DO HOA]`, nó ghi thiếu gì ở file nào. Game vẫn chạy.
- Làm hỏng file: lấy bản cũ bằng `git checkout -- art/<tên file>`.
- Mesh, ảnh, tiếng tự tải lên phải thuộc tài khoản hoặc nhóm sở hữu game, không thì vào game sẽ không hiện.
- Chỉ dùng hình tự làm hoặc có quyền dùng.

`tools/tao-do-hoa-tho.mjs` chỉ tạo file còn thiếu, không ghi đè file đã có.

## Map và đồ của phần chạy sương

**Map lớn (bước 9):** mốc, Attribute và số lượng ghi ở `docs/moc-buoc-9.md`. Mỗi Model trong `CongTrinh` có khối `Goc` ở (0, 0, 0) và thư mục `Moc`; mặt trước nhìn về -Z, nằm gọn trong 120 x 120 stud. Sửa xong chạy `node tests/map-lon.mjs`. Phần dưới đây là của map cũ.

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

## Hai boss bước 5

**CapChoXich**: `Than`, `Dau`, `Ham`, `Duoi`, `ChanTT`, `ChanTP`, `ChanST`, `ChanSP` (chân trước / sau, trái / phải). Chỉ vẽ một con. Xích do game nối từ cổ con này sang cổ con kia, cổ ở cao 4,4 và nhô trước 2,6 stud.
**MeDamLay**: `Goc` (ụ bùn, đứng yên), `Than`, `Dau`, `TayTrai`, `CangTrai`, `TayPhai`, `CangPhai`.
- Ráp như các boss khác: mỗi bộ phận 1 Model, có khối `Khop` là điểm xoay, nhìn về -Z, chân ở y = 0.
- **HieuUngBoss**: `MatXich`, `NuocSau`, `SongBun`, `BunNo`, `DocBay`, `TuXich`. `NuocSau` là vũng nước gây độc nằm lại trên sân, phải nhìn ra ngay nhưng đừng để phát sáng chói.
- Xem thử dáng không cần Studio: `node tools/xem-dang.mjs CapChoXich`, ảnh ra `tmp/dang/`.

## Vẽ 4 nhân vật (bước 5)

Cả 4 bộ đồ nằm trong **một** file: `art/NhanVat.rbxm`. Bộ hiện tại đã duyệt 31/12/2026, ảnh ở `docs/anh-phong-cach/nhan-vat-mau.jpeg`. Sửa bằng mã: sửa `tools/map1/nhan-vat.luau`, dựng bằng `tools/map1/dung.mjs`, lưu place rồi `node tools/tach-quai.mjs <place> KhungNhanVat art/NhanVat.rbxm`. Khối trong cùng bộ phận phải khác tên. Thiếu file này game vẫn chạy, người chơi mặc đồ Roblox của họ.

**Bắt đầu**
1. Mở Studio, tạo place trống. Chuột phải vào `Workspace`, chọn **Insert from File...**, lấy `art/mau/KhungNhanVat.rbxm`.
2. Sẽ thấy 4 người mẫu xám trong mờ đứng cạnh nhau, từ trái qua: `TienPhong`, `ThoSan`, `ThoKhacAn`, `KichSi`. Mặt họ nhìn về **-Z**.
3. Mở một nhân vật trong Explorer: mỗi bộ phận là 1 Model (`Head`, `UpperTorso`, `LeftUpperArm`...). Vẽ giáp, áo, mũ quanh người mẫu, rồi **kéo khối vừa vẽ vào đúng Model của bộ phận đó**. Khối nằm trong bộ phận nào thì đi theo bộ phận đó khi nhân vật cử động.
4. Xong thì chuột phải vào **thư mục ngoài cùng** (`KhungNhanVat`), chọn **Save to File...**, lưu thành `art/NhanVat.rbxm`. Đừng lưu đè lên file khung.
5. Đóng Studio, bấm đúp `dung-game.cmd`, bấm Play. Ở sảnh tới **Tủ Áo** đổi nhân vật để xem.

**Giữ đúng**
- Tên 4 nhân vật và tên các bộ phận. Đủ bộ: `Head`, `UpperTorso`, `LowerTorso`, rồi `Left` / `Right` ghép với `UpperArm`, `LowerArm`, `Hand`, `UpperLeg`, `LowerLeg`, `Foot`.
- Khối `Khop` trong mỗi bộ phận: khối tàng hình ở đúng tâm. **Đừng xóa, đừng dời.** Muốn dời cả nhân vật thì chọn cả Model nhân vật rồi dời.
- `NguoiMau` là khối xám làm mẫu. Quên xóa cũng không sao, game tự bỏ qua. Đừng đặt tên đó cho khối của mình.

**Không cần làm đủ.** Bộ phận nào chưa vẽ thì để nguyên, game bỏ qua. Nên làm trước: `Head`, `UpperTorso`, hai `UpperArm`. Có vẽ `Head` thì game tự giấu tóc và mũ của người chơi.

**Giới hạn**: mỗi nhân vật tối đa khoảng 60 khối, mỗi bộ phận khoảng 10. Không cần hàn, không cần Motor6D. Đừng vẽ dày quá 0,6 stud quanh khớp (khuỷu, gối), không thì cử động sẽ xuyên nhau. Đừng để đồ che mất vũ khí ở **tay phải**. Chừa hai lỗ mắt hoặc mặt nạ để nhận ra mặt trước.

**Gợi ý tạo hình** (nhìn bóng đen cũng phải phân biệt được 4 người):

| Nhân vật | Dáng chính | Chi tiết | Màu |
|---|---|---|---|
| `TienPhong` (Tiên Phong) | To ngang, vai lớn | Giáp sắt nặng, mũ trụ khe mắt, khiên gắn cẳng tay trái | Sắt gỉ, viền đồng |
| `ThoSan` (Thợ Săn) | Gọn, mũ trùm nhọn | Áo choàng mũ trùm, ống tên sau lưng, cung ở tay trái | Xanh rêu, da nâu |
| `ThoKhacAn` (Thợ Khắc Ấn) | Cao, áo dài thẳng | Áo dài thợ thủ công, tạp dề da, dấu ấn phát sáng nhẹ ở tay, ngực | Nâu than, một màu sáng lạnh |
| `KichSi` (Kịch Sĩ) | Mảnh, vạt áo rách bay | Mặt nạ, cổ áo xòe, áo diễn rách nhiều lớp | Đỏ sẫm, trắng ngà |

Bóng múa trong chiêu cuối của Kịch Sĩ dùng luôn đồ `KichSi`, nên vẽ xong là bóng cũng đẹp theo.

**HieuUngNhanVat**: tên giữ nguyên (`KhienSat`, `MuiTen`, `DauAn`...), đủ danh sách ở `src/shared/ArtNames.luau`, mục `HIEU_UNG_NHAN_VAT`. Mũi tên vẽ dài theo -Z, `SoiDay` dài theo X, `DauAn` là trụ nằm. Game tự đổi cỡ `SoiDay` và `DauAn`.

## Hầm mộ, lò rèn (bước 7)

**DiaDiem**: `HamMo`, `LoRen`, `ChiaKhoa`, `DaMai` và thư mục `Tieng`. Hình đang có là hình thô, vẽ lại thoải mái.
- Luật như `DoVat`: khối tàng hình `Goc` ở đáy chính giữa là PrimaryPart, chân ở y = 0, mặt trước là -Z. Mỗi món tối đa 60 khối, 1 đèn.
- `HamMo` giữ 3 Model con: `CanhTrai`, `CanhPhai` (mở hầm thì game cho lún xuống đất), `Xich` (mở thì biến mất). Phía sau cửa để một tấm đen che ruột nhà mồ. Cửa nằm quanh z = -5, người chơi bấm mở ở z = -8.
- `LoRen`: đe ở bên phải phía trước (x 1,4, z -2,8). Ống khói cao là để đứng xa cũng nhận ra, đừng bỏ.
- `HamMo` nên nằm gọn trong 19 x 15 stud, `LoRen` trong 12 x 10: chỗ đặt trên map tính theo cỡ đó.
- `ChiaKhoa` xoay trên nắp rương có chìa, `DaMai` bay lên khi nhặt.
- `Tieng`: `MoHam`, `LoRen` (Folder nhiều tiếng), `NhatChia`, `NhatDa`. Đổi như phần nhạc và tiếng ở dưới.

Hai món lớn không đặt sẵn trong map: từ bước 9 game đặt vào các mốc `Nguc<n>`, `LoRen<n>` của map lớn. Sửa hình hay sửa map quanh đó xong thì chạy `node tests/dia-diem.mjs`: bài này kiểm mọi món có đâm vào cảnh không và có đi bộ tới bấm được không.

`node tools/tao-dia-diem.mjs` không đụng file đã có. Cờ `--lam-lai` thì **ghi đè, mất hết đồ sửa tay**.

## Kẻ canh mộ, sự kiện (bước 7)

**SuKien**: `CanhMoBua`, `CanhMoKiem`, `CanhMoDen` (canh hầm mộ), `KeSan` (kẻ săn người), `XeTang`, `SaoRoi`, `DomLua`, `DomDa`.
- 4 con quái ráp như trong `Quai`: giữ tên các Model bộ phận và khối `Khop` đang có, nhìn về -Z, chân ở y = 0. Bên trong thay gì cũng được.
- Xem dáng không cần Studio: `node tools/xem-quai.mjs CanhMoBua`.

## Quái và đồ của map lớn (bước 9)

Hai file này do máy sinh bằng `node tools/tao-quai-moi.mjs` và `node tools/tao-do-vat-9.mjs`, hình khối thô. Vẽ lại thì cứ lưu đè, đừng chạy lại hai lệnh đó.

**QuaiMoi** (12 Model, giữ tên): `HiepSiSat`, `KeNemVac`, `VeBinhLe` (ba đội quân lâu đài), `KhongLoDa`, `SoiXam`, `PhuThuyTro`, `KySiGiao` (boss ngoài map), `DoTe`, `CaiNgucXich` (boss hầm), `VuaGiaSat`, `DaiTuTe` (boss nóc), `BoDeoBua` (con bọ chạy trốn). Mỗi con có các bộ phận như quái cũ: `Than`, `Dau`, `TayTrai`, `TayPhai`, `ChanTrai`, `ChanPhai`, `VuKhi`; con bốn chân thì `ChanTT`, `ChanTP`, `ChanST`, `ChanSP`. Mỗi bộ phận giữ khối `Khop` (điểm xoay). Chân ở y = 0, mặt quay về -Z. Dưới 50 khối một con. Xem dáng đánh: `node tools/xem-quai.mjs`.

**DoVat9**: `RuongQuy`, `RuongLauDai`, `RuongKho` (có `Nap` với khối `Khop` ở bản lề), `ThungGo`, `BinhDat`, `QuangDa`, `GiaVuKhi`, `LaiBuon`, `BanDoKho`, `An`, `BanThuong`, `KhoBau`, `CuaThap` (6 x 9), `CuaKho` (10 x 12), `TuongGia` (8 x 10). Ba cửa phải giữ đúng cỡ để kín lỗ. Mỗi món giữ khối `Goc` ở chân. Bảy món `Du_theluc`, `Du_bom`, `Du_dao`, `Du_mo`, `Du_bui`, `Du_suong`, `Du_hoisinh` là đồ dùng: vừa là hình trong ô trên màn hình, vừa là món bay ra lúc ném.

Sửa xong chạy `node tests/dia-diem.mjs`.

## Vũ khí, trùm, hiệu ứng mới (bước 10)

Bốn file này máy sinh bằng `node tools/tao-buoc-10.mjs`, toàn khối thô để thử luật chơi. Vẽ lại hết cũng được, cứ lưu đè. Lệnh đó không đụng file đã có.

**VuKhi10**: `DaoGam`, `KiemBan`, `BuaTa`, `LuoiHai`. Luật như `VuKhiMoi`: khối `Cam` là chỗ tay nắm, thân hướng lên trên.

**QuyDaBao**, **VuaSuong**: ráp như các boss khác. Giữ tên các Model bộ phận và khối `Khop` đang có trong file (danh sách ở `src/shared/ArtNames.luau`, mục `BOSS`), nhìn về -Z, chân ở y = 0.
- Quỷ Đá có lúc bay mất rồi rơi xuống: cánh phải to, nhìn bóng là nhận ra.
- Vua Sương đánh bằng kiếm dài: lưỡi kiếm phải nổi khỏi thân để người chơi kịp thấy lúc giơ.
- Xem dáng không cần Studio: `node tools/xem-dang.mjs QuyDaBao`.

**HieuUng10**
- `SetDanh` tia sét đánh xuống, `TiaSet` sét chạy dưới đất, `SongGio` sóng gió tròn, `LuoiSuong` lưỡi sương bay.
- `TiengVong` nằm lại chỗ vua vừa chém, báo sắp chém lần nữa. Phải **dễ thấy** nhưng khác màu dấu báo đòn thật.
- `Chat_mau`, `Chat_bang`, `Chat_doc` nổ ra khi trạng thái phát tác. Ngắn, gọn, đừng che trùm.

## Đổi nhạc và tiếng (bước 6)

Nhạc và tiếng nằm trong `art/AmThanh.rbxm`, 2 thư mục: `Nhac` (8 bài) và `Tieng` (56 tiếng). Tên từng cái, đang dùng gì, lấy ở đâu: `docs/am-thanh.md`.

1. Mở place, vào `ReplicatedStorage > DoHoa > AmThanh`, bấm đúng `Sound` muốn đổi.
2. Dán id mới vào `SoundId`. Bấm nút phát trong Properties để nghe thử.
3. Chỉnh `Volume` (to nhỏ), `PlaybackSpeed` (nhanh, cao giọng), `RollOffMaxDistance` (đứng xa bao nhiêu stud thì hết nghe).
4. Chuột phải vào thư mục `AmThanh`, **Save to File...**, lưu đè `art/AmThanh.rbxm`.

- **Giữ đúng tên** `Sound`. Thiếu tên nào thì chỗ đó im, game không lỗi, Output có dòng `[DO HOA]`.
- 4 tên `SK_XeTang`, `SK_TanLua`, `SK_KeSan`, `GatDon` chưa có `Sound` riêng, đang mượn tiếng khác. Thêm `Sound` đúng tên vào là game dùng ngay.
- Muốn một tiếng đỡ lặp: thay `Sound` bằng `Folder` cùng tên, để nhiều `Sound` bên trong, mỗi lần game bốc một (xem `TrungDon`).
- `Gio_<boss>` và `BaoDon` là tiếng để người chơi né. Phải **ngắn, kêu ngay từ đầu**, đừng chọn tiếng to dần.
- Chỉ dùng tiếng miễn phí công khai trong Creator Store, hoặc tiếng mình tự làm và tải lên bằng tài khoản sở hữu game. Ghi id và nguồn vào `docs/am-thanh.md`.
- `node tools/tao-am-thanh.mjs` không đụng file đã có. Cờ `--lam-lai` thì **ghi đè, mất hết đồ sửa tay**.
