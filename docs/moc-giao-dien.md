# Vẽ lại giao diện (nút, bảng, thanh máu, icon)

Tất cả hình giao diện nằm trong một file: `art/GiaoDien.rbxm`. Sửa trong Roblox Studio, không cần biết code.

Game lo **chỗ đặt, cỡ, chữ và việc bấm**. Bạn lo **màu, độ trong, bo góc, viền, font, ảnh**. Kéo to hay dời mẫu trong file không làm nút trong game to ra hay đổi chỗ.

## Cách làm

1. Mở Roblox Studio, tạo place trống.
2. Kéo file `art/GiaoDien.rbxm` từ thư mục máy vào mục **StarterGui**. Cả bảng mẫu hiện ra màn hình, tên nằm ngay trên từng mẫu. Bảng rộng khoảng 1250 x 980, bị cắt thì thu nhỏ hai bên của Studio.
3. Sửa trong 2 thư mục:
   - `Mau`: nút, thanh, bảng, dấu, chữ.
   - `Icon`: hình nhỏ cho kỹ năng, đồ dùng, vũ khí... Hiện đang trống.
   - `ChuThich` chỉ là chữ ghi tên cho dễ nhìn, game không đọc.
4. Xong thì bấm chuột phải vào `GiaoDien` (cái ngoài cùng), chọn **Save to File...**, lưu đè lên `art/GiaoDien.rbxm`.
5. Chạy `dung-game.cmd` rồi mở place mới dựng để xem.

**Đừng đổi tên** mẫu, icon và các phần tên `Day`, `Chu`, `Nhuom...`. Game tìm theo tên. Lỡ xóa hay đổi tên thì game vẫn chạy, chỗ đó quay về hình gốc, và cửa sổ Output báo một dòng `[DO HOA] GiaoDien: thiếu mẫu...` kèm tên.

## Sửa một mẫu

| Muốn | Làm |
|---|---|
| Đổi màu nền, độ trong | `BackgroundColor3`, `BackgroundTransparency` của mẫu |
| Bo góc, viền, màu loang | sửa hoặc thêm `UICorner`, `UIStroke`, `UIGradient` ngay trong mẫu |
| Dùng ảnh làm nền | thêm một `ImageLabel` vào trong mẫu, cỡ `{1,0},{1,0}`, `BackgroundTransparency` = 1, điền `Image`. Muốn chỉ thấy ảnh thì đặt `BackgroundTransparency` của mẫu = 1 |
| Ảnh khung không bị méo khi kéo dài | `ScaleType` = **Slice**, bấm vào `SliceCenter` để chọn phần giữa. Nên dùng cho mọi khung và nút, vì cùng một mẫu được dùng ở nhiều cỡ |
| Hoa văn nằm trên cả chữ | đặt `ZIndex` của ảnh lớn hơn `ZIndex` của `Chu` (hoặc của `Day` nếu mẫu không có chữ) |
| Đổi font, màu chữ | sửa ở `Chu` bên trong mẫu. Câu chữ trong đó chỉ để xem thử |
| Đổi font cả game | mẫu `Chu` (và `ChuTieuDe`, `ChuThongBao`, `ChuTenBoss`, `ChuDongHo`). Chọn font **có dấu tiếng Việt**. Mấy mẫu này chỉ lấy font và màu viền chữ |

Phần thêm vào chỉ dùng `ImageLabel`, `Frame`, `TextLabel`. Nút và script để trong mẫu sẽ bị bỏ qua. Ảnh trang trí không cướp cú bấm, khỏi lo.

### Ba phần đặc biệt

- **`Day`**: phần đầy của thanh (máu còn bao nhiêu) hoặc của nút kỹ năng. Game tự kéo dài ngắn. Đổi màu, thêm ảnh vào trong nó được.
- **`Chu`**: kiểu chữ của mẫu đó.
- **`Nhuom...`**: phần này game tự tô màu để báo tin, ví dụ viền thẻ theo bậc đồ, chấm theo màu đồng đội. Vẽ phần này màu trắng hoặc xám. Muốn ảnh của mình được tô màu theo thì đặt tên ảnh bắt đầu bằng `Nhuom`, ví dụ `NhuomVien`.

### Mẫu đi theo cặp

Game đổi từ mẫu này sang mẫu kia để báo tình trạng. Sửa một cái thì sửa cả cái còn lại, và để hai cái **nhìn khác nhau rõ**.

| Bình thường | Khi đổi |
|---|---|
| `NutKyNang` (đang hồi) | `NutKyNangSan` (bấm được) |
| `NutChieuCuoi` (đang nạp) | `NutChieuCuoiSan` (đầy) |
| `Nut` | `NutChinh` (nút chính), `NutTat` (chưa bấm được) |
| `KhungGoiY` | `KhungGoiYXong` (làm đúng rồi) |
| `KhungDongDoi` + `ThanhDongDoi` | `KhungDongDoiGuc` + `ThanhCuu` (đang gục) |
| `BanDoNho` | `BanDoTo` (nên để nền kín, vì nó che các thứ phía dưới) |

### Muốn một nút hay một bảng khác hẳn

Nhân đôi mẫu chung (`NutTron`, `Bang`...) ngay trong thư mục `Mau` rồi đặt tên theo bảng này. Không có thì game dùng mẫu chung.

| Tên | Dùng cho |
|---|---|
| `Nut_Danh`, `Nut_Ne`, `Nut_Do`, `Nut_Khoa`, `Nut_Binh`, `Nut_Doi` | từng nút đánh trên điện thoại |
| `Bang_tui` | bảng túi đồ |
| `Bang_buon`, `Bang_cho` | hai bảng mua bán |
| `Bang_ren`, `Bang_lo` | bảng rèn, bảng lò |
| `Bang_tru`, `Bang_thuong`, `Bang_thay`, `Bang_bia`, `Bang_am`, `Bang_nhanvat` | trụ, chọn thưởng, thay đồ, bia, cài đặt âm thanh, chọn nhân vật |

## Thêm icon

Vào thư mục `Icon`, chọn đúng tên, điền `Image`. Để trống thì game dùng chữ hoặc hình cũ, nên làm được cái nào thêm cái đó.

- Ảnh vuông, nền trong suốt, 256 x 256 là đủ. Nhìn rõ khi thu nhỏ còn khoảng 36 chấm, bản đồ thì khoảng 18 chấm.
- Muốn icon không đè chữ của nút kỹ năng thì không cần làm gì: lúc đang hồi game tự làm mờ icon và hiện số, bấm được thì chỉ còn icon.
- `DiaDiem_Dau` vẽ màu trắng, vì game tô theo màu từng người.

## Quyền của ảnh

Ảnh tải lên Roblox phải thuộc **tài khoản hoặc nhóm đang sở hữu game**. Ảnh ở tài khoản khác thì vào trang quản lý ảnh đó trên Creator Hub, phần Permissions, cấp quyền cho game. Không thì người chơi không thấy ảnh, dù trong Studio của bạn vẫn thấy.

Ảnh nào không tải được, Output báo `[DO HOA] GiaoDien: ảnh không tải được...` kèm tên. Icon thì tự về chữ như cũ. Ảnh nền thì chỗ đó trống, còn màu nền của mẫu, nên đừng để nền trong suốt hẳn khi chưa chắc ảnh hiện được.

## Kiểm lại trước khi gửi

- Chữ trên nút còn đọc rõ, nhất là nút tắt và số đếm ở nút kỹ năng.
- Nhìn thử ở cỡ điện thoại: thẻ **Test > Device** trong Studio.
- Máu, thể lực, máu boss vẫn phân biệt được khi liếc qua.

## Danh sách mẫu

### Nút
| Tên | Dùng cho |
|---|---|
| `NutDanh` | nút đánh to |
| `NutTron` | né, đỡ, khóa, bình, đổi |
| `NutKyNang` | kỹ năng đang hồi |
| `NutKyNangSan` | kỹ năng bấm được |
| `NutChieuCuoi` | chiêu cuối đang nạp |
| `NutChieuCuoiSan` | chiêu cuối đầy |
| `NutDoDung` | dùng đồ, đổi đồ (điện thoại) |
| `ODoDung` | ô đồ dùng 1-4 (máy tính) |
| `Nut` | nút thường, nút TÚI |
| `NutChinh` | nút chính, nút đang chọn |
| `NutTat` | nút chưa bấm được |
| `NutDong` | nút đóng bảng |
| `NutBanDo` | 4 nút trên bản đồ to |

### Thanh
| Tên | Dùng cho |
|---|---|
| `ThanhMau` | máu của mình |
| `ThanhTheLuc` | thể lực |
| `ThanhBoss` | máu boss |
| `ThanhTru` | điểm trụ của boss |
| `ThanhDongDoi` | máu đồng đội |
| `ThanhCuu` | điểm cứu người gục |
| `ThanhQuai` | máu trên đầu quái |
| `ThanhKeo` | thanh kéo âm lượng |
| `NumKeo` | núm của thanh kéo |

### Bảng, khung
| Tên | Dùng cho |
|---|---|
| `Bang` | bảng to: túi, shop, rèn, cài đặt |
| `BangTongKet` | bảng cuối trận |
| `The` | thẻ, ô nhỏ trong bảng |
| `TheVien` | thẻ có viền màu (đang cầm, bậc đồ) |
| `KhungSanh` | dòng trên đầu màn ở sảnh |
| `KhungGoiY` | gợi ý người mới |
| `KhungGoiYXong` | gợi ý: làm được rồi |
| `KhungDongDoi` | khung đồng đội |
| `KhungDongDoiGuc` | đồng đội đang gục |
| `KhungGuc` | mình đang gục |
| `KhungBoss` | sau tên + máu boss (đang để trong suốt) |
| `KhungDongHo` | sau đồng hồ sương (đang để trong suốt) |
| `KhungDoCap` | sau nút TÚI + cấp (đang để trong suốt) |
| `KhungCuon` | danh sách cuộn: chỉ lấy màu, hình thanh cuộn |

### Bản đồ, dấu
| Tên | Dùng cho |
|---|---|
| `BanDoNho` | khung bản đồ góc màn |
| `BanDoTo` | khung bản đồ mở to |
| `NenDauBanDo` | miếng nền dưới hình địa điểm |
| `DauToi` | mình trên bản đồ |
| `DauDongDoi` | chấm đồng đội trên bản đồ |
| `DauXeTang` | xe tang trên bản đồ |
| `VongBiSan` | vòng quanh người bị săn trên bản đồ |
| `MuiTen` | mũi tên ở mép màn |
| `MuiTenSuong` | mũi tên chỉ vòng an toàn |
| `DauGuc` | dấu trên đầu người gục (game tự lật ngược) |
| `DauBiSan` | dấu trên đầu người bị săn (game tự lật ngược) |
| `ChamKhoa` | chấm khóa mục tiêu |
| `VachKinh` | vạch màu của mảnh kính ở lò |

### Chữ
| Tên | Dùng cho |
|---|---|
| `Chu` | chữ chung của cả game |
| `ChuTieuDe` | tên bảng |
| `ChuThongBao` | thông báo giữa màn |
| `ChuTenBoss` | tên boss |
| `ChuDongHo` | đồng hồ sương |

## Danh sách icon
| Tên | Hình gì |
|---|---|
| `Nut_Danh` | nút đánh |
| `Nut_Ne` | nút né |
| `Nut_Do` | nút đỡ |
| `Nut_Khoa` | nút khóa mục tiêu |
| `Nut_Binh` | nút uống bình |
| `Nut_Doi` | nút đổi vũ khí |
| `KyNang_TienPhong` | kỹ năng Tiên Phong |
| `KyNang_ThoSan` | kỹ năng Thợ Săn |
| `KyNang_ThoKhacAn_lua` | Thợ Khắc Ấn: sắp đặt ấn lửa |
| `KyNang_ThoKhacAn_gio` | Thợ Khắc Ấn: sắp đặt ấn gió |
| `KyNang_ThoKhacAn_troi` | Thợ Khắc Ấn: sắp đặt ấn trói |
| `KyNang_KichSi_do` | Kịch Sĩ: đang đeo mặt đỏ |
| `KyNang_KichSi_trang` | Kịch Sĩ: đang đeo mặt trắng |
| `ChieuCuoi_TienPhong` | chiêu cuối Tiên Phong |
| `ChieuCuoi_ThoSan` | chiêu cuối Thợ Săn |
| `ChieuCuoi_ThoKhacAn` | chiêu cuối Thợ Khắc Ấn |
| `ChieuCuoi_KichSi` | chiêu cuối Kịch Sĩ |
| `VuKhi_ChuyDai` | chùy dài |
| `VuKhi_GuomDai` | gươm dài |
| `VuKhi_RiuLon` | rìu lớn |
| `VuKhi_GiaoDai` | giáo dài |
| `VuKhi_DaoGam` | dao găm (bước 10, file cũ chưa có tên này: nhân bản `VuKhi_GiaoDai` rồi đổi tên) |
| `VuKhi_KiemBan` | kiếm bản (như trên) |
| `VuKhi_BuaTa` | búa tạ (như trên) |
| `VuKhi_LuoiHai` | lưỡi hái (như trên) |
| `Du_theluc` | Thuốc Thể Lực |
| `Du_bom` | Bom Lửa |
| `Du_dao` | Dao Ném |
| `Du_mo` | Mỡ Lửa |
| `Du_bui` | Bụi Sao |
| `Du_suong` | Bùa Trốn Sương |
| `Du_hoisinh` | Bùa Hồi Sinh |
| `Du_sanh` | Mảnh Sành |
| `Du_keo` | Kẹo Lặng |
| `Du_dau` | Đầu Lâu Mồi |
| `Bua_mau` | bùa máu tối đa |
| `Bua_satthuong` | bùa sát thương |
| `Bua_phathe` | bùa phá thế |
| `Bua_theluc` | bùa thể lực |
| `Bua_nere` | bùa né |
| `Bua_giap` | bùa giáp |
| `Bua_hutmau` | bùa hút máu |
| `Bua_domsang` | bùa Đốm Sáng |
| `Bua_chanhanh` | bùa chân nhanh |
| `Do_da` | đá rèn |
| `Do_chia` | chìa khóa |
| `Do_binh` | bình máu |
| `DiaDiem_TruChuong` | trụ chuông |
| `DiaDiem_LauDai` | lâu đài |
| `DiaDiem_PhaoDai` | pháo đài |
| `DiaDiem_ThiTran` | thị trấn |
| `DiaDiem_NhaThoLon` | nhà thờ lớn |
| `DiaDiem_NhaNguyen` | nhà nguyện |
| `DiaDiem_PheTich` | phế tích |
| `DiaDiem_TraiChinh` | trại chính |
| `DiaDiem_HamMo` | hầm mỏ |
| `DiaDiem_Thap` | tháp ấn |
| `DiaDiem_Nguc` | hầm mộ khóa |
| `DiaDiem_LoRen` | lò rèn |
| `DiaDiem_BossMap` | boss ngoài map |
| `DiaDiem_KhoBau` | kho báu |
| `DiaDiem_Bo` | bọ đeo bùa |
| `DiaDiem_CotGio` | cột gió |
| `DiaDiem_Dau` | dấu người chơi cắm (vẽ màu trắng, game tô màu từng người) |

## Cho người làm code

- Số liệu gốc ở `Theme.KHUNG`, `Theme.ICON` (`src/shared/Theme.luau`), phần khoác hình ở `src/client/GiaoDien.luau`.
- `tools/tao-giao-dien.mjs` sinh bản đầu của file. File đã có thì nó bỏ qua. `--lam-lai` ghi đè và **mất hết phần đã vẽ**. Thêm mẫu mới thì sinh ra file khác bằng `--ra`, rồi chép mẫu mới sang.
- Kiểm: `luau tests/giao-dien.spec.luau` và autotest `chayUi`.
