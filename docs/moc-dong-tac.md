# Làm lại động tác (người, quái, boss)

Không cần biết code. **Người giữ `art/DongTac.rbxm`: enkienn.** Người khác đừng sửa file này, cần thêm động tác thì nhắn enkienn. Có 2 file:

| File | Để làm gì |
|---|---|
| `art/mau/KhungDongTac.rbxm` | **Chỗ tập diễn.** Người cầm từng vũ khí, mọi boss, mọi quái của Map 1 và Map 2, kèm sẵn mọi động tác đang có. Game không đọc file này. |
| `art/DongTac.rbxm` | **Chỗ game đọc.** Bên trong là các thư mục mang tên từng con, đã có `LaoTuong`, `QuaChanSat`, còn lại đang trống. Bỏ động tác vào đúng thư mục, đúng tên là game dùng. |

Chỗ nào chưa có động tác mới thì game dùng dáng cũ. Làm được cái nào bỏ vào cái đó, không cần làm đủ bộ.

**Đổi động tác không đổi độ khó.** Giờ trúng đòn, tầm đánh, sát thương nằm ở code. Game tự kéo giãn động tác cho khớp, nên bạn làm dài ngắn bao nhiêu giây cũng được.

## Mốc `Trung`: thứ duy nhất phải nhớ

Mỗi **đòn đánh** phải có một mốc tên `Trung` (viết đúng hoa thường, không dấu), đặt ở **đúng khung hình vũ khí chạm người**.

- Từ đầu tới `Trung`: game kéo cho vừa thời gian báo đòn.
- Từ `Trung` tới cuối: game kéo cho vừa thời gian thu đòn về.
- Quên mốc này thì đòn đó quay về dáng cũ, cửa sổ Output ghi `[DO HOA] art/DongTac.rbxm ... thiếu mốc Trung`.

Dáng giữ và dáng lặp thì **không cần** `Trung`: `Dung`, `Di`, `Choang`, `Loang`, `Gam`, `Nga`, `Khung`, `Chet`, `Do`, `guard`, `stun`, `dead`, `guc`, `dodge`.

## Cách A: sửa trong Roblox Studio

**Mở khung**
1. Mở Studio, tạo place trống.
2. Kéo `art/mau/KhungDongTac.rbxm` từ thư mục máy vào **Workspace**. Các con đứng thành hàng, tên nằm trên đầu.
3. Kéo `art/DongTac.rbxm` vào **ServerStorage**. Đây là chỗ bỏ hàng đã làm xong.

**Sửa một động tác có sẵn**
1. Mở **Animation Editor** ở thẻ **Avatar**, rồi bấm vào con muốn sửa.
2. Bấm nút **⋯** ở góc trái cửa sổ Animation Editor, chọn **Load**, chọn tên động tác (ví dụ `BoChuy`).
3. Kéo vạch thời gian tới chỗ muốn sửa, bấm vào bộ phận rồi xoay. Phím `R` đổi giữa dời và xoay, phím cách để chạy thử.
4. Muốn đánh sớm hay muộn hơn thì kéo các mốc, **nhớ kéo cả mốc `Trung` theo**.
5. **⋯ > Save**.

**Đặt mốc `Trung`** (khi làm mới từ đầu, hoặc lỡ xóa mất)
- Ở hàng trên cùng của bảng thời gian, bấm chuột phải vào dấu mốc nằm đúng lúc trúng đòn, chọn **Rename Key Keyframe**, gõ `Trung`.
- Cách khác: thêm một Animation Event tên `Trung` ở đúng chỗ đó. Game nhận cả hai.

**Làm mới từ đầu:** **⋯ > Create New** (hoặc **New**), đặt tên theo bảng ở dưới. Làm xong **⋯ > Save**.

**Đưa vào game**
1. Trong Explorer, mở `KhungDongTac > DongTac`, mở thư mục tên con vừa sửa. Bản vừa lưu nằm ở đó.
2. Chép nó (Ctrl+C), bấm vào thư mục **cùng tên** trong `ServerStorage > DongTac`, dán vào trong (chuột phải > **Paste Into**). Trong đó có bản cũ cùng tên thì xóa bản cũ.
   - `NGUOI_GuomDai`, `NGUOI_RiuLon`, `NGUOI_GiaoDai` thì dán vào `NGUOI`.
3. Chuột phải vào thư mục `DongTac` trong **ServerStorage**, chọn **Save to File...**, lưu **đè** lên `art/DongTac.rbxm`.
4. Chạy `dung-game.cmd`, bấm Play xem thử. Mở cửa sổ Output: không có dòng `[DO HOA] art/DongTac.rbxm` là ổn.
5. Đẩy lên: `git pull`, `git add art/DongTac.rbxm`, `git commit -m "động tác ..."`, `git push`.

Không phải tải động tác lên Roblox, không cần ID. Game đọc thẳng từ file.

**Đừng bấm** biểu tượng **Curve Editor**, và đừng chọn **Promote to Channel Animation**. Hai chỗ đó đổi động tác thành `CurveAnimation`, game không đọc được và **không đổi ngược lại được**. Lỡ rồi thì bỏ bản đó, **Load** lại bản cũ mà làm.

## Cách B: làm trong Blender

Cách này **chưa ai thử hết từ đầu tới cuối**, nên thử với 1 đòn trước.

1. Trong Studio, xuất con cần làm ra file (chuột phải vào con đó > **Export Selection...**), mở file ấy trong Blender.
2. Gắn xương, **tên xương trùng tên bộ phận** (`Than`, `TayPhai`... hoặc `UpperTorso`, `RightUpperArm`...). Diễn xong thì xuất **FBX** có animation.
3. Trong Studio, chọn đúng con đó, mở Animation Editor, **⋯ > Import > From FBX Animation...**, chọn file FBX. Studio có thể báo hình trong FBX khác hình đang chọn: chọn **Selected**.
4. Chạy thử. Người bị to nhỏ hay lệch chỗ thì thường do cỡ xuất của Blender, chỉnh `Scale` lúc xuất FBX.
5. Đặt mốc `Trung`, **Save**, rồi làm tiếp phần **Đưa vào game** ở trên. Bản lưu ra phải là `KeyframeSequence` (xem ở ô `ClassName` trong bảng Properties).

## Mẹo và luật

- **Đừng đổi tên bộ phận** trong khung. Game tìm theo tên.
- Khối nhỏ tên `Hinh` dính sẵn vào bộ phận, đừng xoay riêng. Vũ khí của người chơi dính vào bàn tay phải, muốn xoay nó thì xoay `RightHand`. Vũ khí của quái (`VuKhi`) thì là bộ phận riêng, xoay được.
- `CaNguoi` là cái đĩa vàng dưới chân quái và boss. Kéo nó lên xuống hay nghiêng là cả con đi theo. Dùng để nhảy, khuỵu, đổ người.
- `Goc` (gốc cây, ụ bùn dưới chân boss) đứng riêng, `CaNguoi` nhấc lên thì gốc vẫn bám đất.
- Bộ phận bạn không đặt mốc nào:
  - Ở quái và boss thì nó đứng yên.
  - Ở người chơi thì nó theo dáng đi đứng bình thường của Roblox. Nhờ vậy vừa đánh vừa chạy thì chân vẫn bước. Muốn khóa chân thì đặt mốc cho chân.
- Mọi kiểu Easing đều dùng được.
- `Dung` nên có mốc đầu và cuối giống nhau và bật **Looping**, không thì mỗi vòng giật một cái.
- Dáng giữ (`guard`, `Choang`...) có nhiều mốc thì chạy một lượt rồi đứng ở mốc cuối. Bật **Looping** thì chạy vòng.
- Vòng xoay quá nửa vòng thì phải có mốc ở giữa, vì từ mốc này sang mốc kia Roblox luôn xoay đường ngắn.
- Người chơi cao thấp khác nhau, quái tinh anh to hơn: game tự phóng phần dời chỗ theo, không cần làm bản riêng.

### Động tác riêng cho từng vũ khí
Thêm `_` và tên vũ khí: `light1_GuomDai` chỉ dùng khi cầm gươm, còn `light1` là bản chung cho vũ khí chưa có bản riêng. Tên vũ khí: `ChuyDai`, `GuomDai`, `RiuLon`, `GiaoDai`. Sau này thêm vũ khí mới thì cứ đặt đuôi bằng tên của nó.

### `Di`: dáng đi (chưa con nào có, thêm được)
Quái và boss nhận thêm động tác `Di`, một vòng gồm 2 bước chân, mốc đầu giống mốc cuối. Game chạy nó theo **quãng đường đi được**, nên chân không trượt. Một vòng dài chừng: quái đi 2 chân 6 stud, quái 4 chân 9 stud, boss 2 chân 6 stud, Cặp Chó Xích 8 stud. Không có `Di` thì chân bước kiểu cũ.

### Game báo gì trong Output
| Chữ | Nghĩa là |
|---|---|
| `thiếu mốc Trung` | Đòn đánh chưa có mốc `Trung` |
| `không có động tác tên này` | Gõ sai tên, xem bảng dưới |
| `không có con nào tên này` | Thư mục sai tên |
| `không có bộ phận nào đúng tên` | Động tác làm trên một con khác, hoặc bộ phận bị đổi tên |
| `là CurveAnimation` | Lỡ bấm Curve Editor, xem ở trên |
| `có 2 cái trùng tên` | Quên xóa bản cũ |

Mọi lỗi gom vào **một dòng**, và chỗ lỗi dùng dáng cũ.

## Bảng tên

Số trong ngoặc: giây **báo đòn** + giây **thu đòn**. Biết để diễn cho đúng nhịp, không bắt buộc làm đúng số đó.

### `NGUOI`: người chơi
Bộ phận: `LowerTorso`, `UpperTorso`, `Head`, và `Left` / `Right` + `UpperArm`, `LowerArm`, `Hand`, `UpperLeg`, `LowerLeg`, `Foot`.

| Tên | Là gì |
|---|---|
| `light1`, `light2`, `light3` | 3 nhát đánh thường nối nhau (0,16 + 0,26; nhát 3: 0,24 + 0,38). Gươm nhanh hơn, rìu chậm hơn |
| `heavy` | Đòn nặng (0,42 + 0,43) |
| `finish` | Đòn kết liễu boss đang choáng (0,5 + 0,7) |
| `heal` | Uống bình, `Trung` là lúc máu hồi (1 + 0,2) |
| `shot` | Thợ Săn bắn cung, cung ở tay trái (0,26 + 0,26) |
| `skill_TienPhong` | Quật: ôm nhấc lên rồi quật xuống (0,38 + 0,42) |
| `ult_TienPhong` | Vòng Khiên: giơ hai tay, đấm xuống đất (0,45 + 0,4) |
| `skill_ThoSan` | Dây Bẫy: cúi xuống căng dây (0,3 + 0,25) |
| `ult_ThoSan` | Mưa Tên: giương cung lên trời (0,5 + 0,4) |
| `skill_ThoKhacAn` | Đặt Ấn: ấn lòng bàn tay xuống (0,28 + 0,22) |
| `ult_ThoKhacAn` | Kích Ấn: khép hai tay rồi bung ra (0,4 + 0,35) |
| `skill_KichSi` | Đổi Mặt Nạ: vuốt tay qua mặt (0,1 + 0,18) |
| `ult_KichSi` | Vở Cuối: cúi chào rồi dang tay (0,45 + 0,35) |
| `dodge` | Lộn né, cả động tác gói trong 0,5 giây |
| `guard` | Đang giơ đỡ |
| `stun`, `dead` | Choáng; chết |
| `guc` | Bò lúc bị gục, lặp theo quãng đường bò |

### Boss đêm
Boss nào cũng có: `Dung` đứng chờ, `Choang` bị vỡ thế, `Gam` gầm lúc ra trận và đổi pha, `Nga` ngã chết.

| Thư mục | Đòn |
|---|---|
| `KeGacChuong` Kẻ Gác Chuông | `BoChuy` bổ chùy trước mặt (0,9 + 1) · `QuetVong` quét ngang rộng (0,7 + 0,85) · `DamChan` dậm chân, sóng tỏa ra (1 + 0,9) · `LaoVai` lao vai thẳng tới (1,1 + 1,5) |
| `CapChoXich` Cặp Chó Xích | `Ngoam` ngoạm (0,7 + 0,7) · `NgoamNua` ngoạm nhát hai (0,6 + 0,85) · `Vo` vồ thẳng tới (0,9 + 0,9) · `GiatXich` hai con cùng giật căng xích (1,05 + 0,8) · `QuayXich` quay xích quanh mình (0,95 + 1,1) |
| `QuyDaBao` Quỷ Đá Gọi Bão | `Cao` cào (0,8 + 1,1) · `CaoNguoc` cào ngược lại (0,7 + 1,35) · `BoNhao` bay lên biến mất rồi bổ xuống (2,1 + 1,65) · `VoCanh` vỗ cánh ra sóng gió (1 + 1,25) · `GoiSet` gọi sét (1,25 + 1,25) · `TiaSet` phóng tia sét (1 + 1,35) · `LaoCanh` lao cánh (1 + 1,55) |
| `VuaSuong` Vua Trong Sương | `ChemXuong` bổ xuống (1 + 1,6) · `QuetKiem` quét ngang (0,85 + 1,25) · `QuetNguoc` quét ngược lại (0,75 + 1,3) · `CamKiem` cắm kiếm xuống đất (1,05 + 1,4) · `XeSuong` xé sương (0,95 + 1,3) · `DamSuong` đâm lướt (1 + 1,5) · `BuocSuong` tan vào sương rồi hiện ra chém (1,75 + 1,6) |
| `CoThuTro` Cổ Thụ Tro | `CanhQuat` cành quật ngang (0,95 + 1,3) · `DapGoc` đập quanh gốc (1,05 + 1,4) · `SongRe` sóng rễ tỏa ra (1,15 + 1,3) · `ReTroi` rễ trồi thành nhiều đường (1,2 + 1,4) · `TanLua` thả tàn lửa rơi xuống (1,3 + 1,1) |
| `MeDamLay` Mẹ Đầm Lầy | `QuatTay` quạt tay (0,95 + 1,2) · `VaNguoc` vả ngược lại (0,8 + 1,2) · `DapBun` đập bùn quanh mình (1,1 + 1,3) · `SongBun` sóng bùn tỏa ra (1,15 + 1,2) · `PhunDoc` phun độc nhiều đường (1,05 + 1,2) · `DangNuoc` dâng nước, nổ từng vũng (1,35 + 1) |
| `NuHoangGuong` Nữ Hoàng Gương | `ChemNgang` lướt tới chém ngang (0,8 + 0,9) · `ChemNguoc` chém ngược lại (0,7 + 1) · `ChemBo` bổ xuống (1 + 1,4) · `ManhGuong` phóng mảnh gương (0,9 + 1,1) · `LuotGuong` lướt thẳng xuyên qua (0,95 + 1,2) · `HienHinh` biến mất rồi hiện ra chém (1,7 + 1,3) · `TachHinh` tách làm ba (0,9, không có phần thu đòn) · `VoGuong` gương vỡ tỏa ra (0,7 + 0,8) · `Loang` loạng choạng lúc hình giả bị phá (dáng giữ) |
| `LaoTuong` Lão Tướng Ba Binh Khí | Gươm: `GuomBo` (0,95 + 1,4) · `GuomQuet` (0,8 + 1,15) · `GuomLao` (1 + 1,4). Giáo: `GiaoDam` (0,95 + 1,35) · `GiaoQuet` (0,9 + 1,25) · `GiaoCam` (1,1 + 1,4). Tay không: `DamLien` (0,75 + 1) · `Vat` (1,05 + 1,7) · `GiamDat` (1,1 + 1,35). **Đã làm.** Đừng thêm `Dung`, `Di`: code chỉ đọc một bản cho cả ba pha, pha 2 và 3 sẽ đứng thế cầm gươm |

Hai trùm `QuyDaBao`, `VuaSuong` và 4 vũ khí mới nằm ở khung `art/mau/KhungDongTac10.rbxm`. Trong `art/DongTac.rbxm` chưa có thư mục của hai trùm này: tự tạo 2 **Folder** đúng tên `QuyDaBao`, `VuaSuong` rồi bỏ động tác vào.

### Quái
Con nào cũng có: `Dung` đứng, `Khung` khựng khi trúng đòn, `Choang` vỡ thế, `Chet` chết. Con có đỡ đòn thêm `Do`.

| Thư mục | Đòn |
|---|---|
| `LinhDaoNgu` Lính đào ngũ (và Đội trưởng) | `ChemDon` chém một nhát (0,7 + 0,8) · `ChemDoi` rồi `ChemHai` chém hai nhát nối nhau (0,62 + 0,3; 0,52 + 1) · `BoManh` bổ mạnh (1,05 + 1,3) |
| `XaThu` Xạ thủ | `BanNo` bắn nỏ (1 + 0,7) |
| `ChoTro` Chó tro | `Can` lao tới cắn (0,6 + 0,7) |
| `CanhMoBua` Kẻ Nện Huyệt | `BuaBo` búa bổ (1,05 + 1,25) · `BuaQuet` quét (0,85 + 0,95) · `BuaDat` nện đất quanh mình (1,25 + 1,4) · `BuaHuc` húc tới (0,8 + 1) |
| `CanhMoKiem` Kẻ Gác Quan Tài | `KiemChem`, `KiemTra`, `KiemDam` ba nhát nối nhau: chém, chém trả, đâm (0,62 + 0,2; 0,6 + 0,3; 0,66 + 1,6) · `KiemXoay` xoay một vòng (0,85 + 1,3) · `KiemLao` lao tới (0,7 + 1,2) · `Do` |
| `CanhMoDen` Kẻ Cầm Đèn Tang | `DenRoi` gọi lửa rơi (0,7 + 0,8) · `DenCau` ném cầu lửa (0,85 + 0,7) · `DenQuat` quật đèn (0,72 + 0,8) |
| `KeSan` Kẻ Săn Trong Sương | `SanChem` chém (0,62 + 0,7) · `SanVong` chém vòng quanh (0,9 + 1) · `SanLao` lao tới (0,72 + 0,9) |
| `HiepSiSat` Hiệp sĩ sắt | `SatChem` chém (0,75 + 0,8) · `SatHat` hất rồi `SatTra` chém trả (0,62 + 0,35; 0,6 + 1,1) · `Do` |
| `KeNemVac` Kẻ ném vạc | `VacNem` ném vạc lửa (0,95 + 1) · `VacDap` đập vạc trước mặt (1 + 1,2) |
| `VeBinhLe` Vệ binh | `LeDam` đâm lao tới (0,7 + 0,9) · `LeQuet` quét ngang (0,72 + 0,8) |
| `KhongLoDa` Khổng Lồ Phủ Rêu | `DaNen` nện đất, sóng tỏa ra (1,3 + 1,6) · `DaQuet` quét tay (1 + 1,1) · `DaDam` đấm thẳng (1,15 + 1,4) · `DaNem` ném đá (1 + 0,9) |
| `SoiXam` Sói Đầu Đàn Ba Sẹo | `SoiVo`, `SoiVo2`, `SoiVo3` vồ ba cú liền (0,72 + 0,12; 0,58 + 0,12; 0,7 + 2) · `SoiVay` quật quanh mình (0,75 + 0,9) · `SoiGam` gầm tỏa sóng (1 + 1) |
| `PhuThuyTro` Mụ Phù Thủy Tro | `TroChum` bắn chùm tro (0,9 + 0,8) · `TroMua` mưa tro (0,85 + 1) · `TroDay` đẩy bật quanh mình (0,8 + 1) |
| `KySiGiao` Kỵ Sĩ Mất Ngựa | `GiaoPhong` phóng cả người theo giáo (0,85 + 1,3) · `GiaoQuet` quét rộng (0,85 + 0,9) · `GiaoDam`, `GiaoDam2` đâm hai nhát (0,65 + 0,2; 0,6 + 1,5) · `Do` |
| `DoTe` Đồ Tể Hầm Rượu | `TeChat`, `TeChat2`, `TeBo` chặt, chặt, bổ (0,68 + 0,2; 0,58 + 0,25; 0,9 + 1,6) · `TeHuc` húc tới (0,8 + 1,1) |
| `CaiNgucXich` Cai Ngục Kéo Xích | `XichQuat` quật xích (0,8 + 0,8) · `XichVong` quay xích một vòng (1,05 + 1,2) · `XichSong` đập xích, sóng tỏa ra (1 + 1,1) · `XichPhong` phóng xích ra xa (0,8 + 0,9) |
| `VuaGiaSat` Vị Vua Rỗng | `VuaChem`, `VuaChem2`, `VuaDam` chém, chém, đâm (0,66 + 0,18; 0,6 + 0,2; 0,75 + 1,5) · `VuaNen` nện đất, sóng tỏa ra (1,15 + 1,4) · `VuaLao` lao tới (0,8 + 1,1) · `VuaXoay` xoay một vòng (0,9 + 1,1) · `Do` |
| `DaiTuTe` Đại Tư Tế Tàn Lửa | `LeChum` bắn chùm lửa (0,85 + 0,7) · `LeMua` mưa lửa (0,85 + 0,8) · `LeSong` sóng lửa tỏa ra (1 + 0,9) · `LeGay` quật gậy (0,8 + 0,9) |
| `QuaChanSat` Quạ Chân Sắt | `QuaBo` vọt lên rồi bổ xuống (0,95 + 1,1) · `Di` một vòng đập cánh. **Đã làm.** Có `Dung` thì phải có `Di` |
| `BoDeoBua` Bọ Đeo Bùa | Không đánh, chỉ có 4 dáng chung |

Bộ phận của quái và boss: bấm vào khung là thấy tên. Quái 2 chân: `Than`, `Dau`, `TayPhai`, `TayTrai`, `ChanPhai`, `ChanTrai`, có con thêm `VuKhi`. Quái 4 chân: `Than`, `Dau`, `Duoi`, `ChanTT`, `ChanTP`, `ChanST`, `ChanSP` (trước trái, trước phải, sau trái, sau phải).

## Cho bên code

- Đọc: `src/shared/DongTacLogic.luau`. Đọc 1 lần lúc vào game (cuối `PlayerView.luau`), xong `DongTac` có gì mới cũng không đọc lại.
- Sinh lại khung khi thêm quái, boss hay vũ khí: `node tools/tao-khung-dong-tac.mjs --lam-lai`. Nó chép hình mới nhất và dáng cũ trong code, **không** chép động tác đã làm trong `art/DongTac.rbxm`, và ghi đè `KhungDongTac.rbxm`: bạn làm đồ họa có lưu gì trong đó thì chép ra trước.
- Hình trong khung: con vẽ lại bằng khối gộp mà khớp nằm khác chỗ bản cũ thì hiện bằng hộp cùng cỡ, cho file nhẹ.
- Lão Tướng, Quạ Chân Sắt: mốc nằm ở `tools/map1/dong-tac.luau`, xuất và tự kiểm bằng `node tools/map1/dong-tac.mjs`. Lúc trúng giữ đúng tay và vũ khí của dáng cũ nên tầm đòn không đổi. Sửa tay trong Studio thì đừng chạy lại lệnh này, nó ghi đè hai thư mục đó.
- `art/DongTac.rbxm` đã có thì công cụ không bao giờ đụng vào. Có con mới thì thêm thư mục trống bằng tay.
- Kiểm: `luau tests/dong-tac.spec.luau`, `node tests/dong-tac.mjs`, `tools\autotest.ps1 -Phan chayDong -TimeoutSec 420`.
