# Hợp đồng bước 9: map lớn, lâu đài, địa điểm xáo mỗi trận

Chủ dự án (2026-12-26): "map quá nhỏ", "hãy làm cơ chế map y hệt" thể loại Nightreign gốc.
**Bám sát LUẬT của bản gốc. Hình, bố cục, tên, chữ thì TỰ LÀM**, không chép sơ đồ map hay tên riêng của game khác. Trung cổ u tối, không kiểu Việt Nam.

Không sửa file có sẵn trong `art/` (bạn của chủ dự án đang vẽ). Hình mới = file `.rbxm` mới, sinh bằng `tools/tao-*.mjs`. Kiểm: `md5sum -c /d/tools/tmp/art-truoc-9.md5`.

## Quy mô và nhịp
- Map 2.400 x 2.400 stud (`R.HALF = 1200`), gấp 16 lần diện tích cũ. Tâm map dời ra xa sảnh (sảnh ở z = -900): đề xuất (0, 0, 2000), mọi chỗ đọc mốc `TamBanDo`, không ghi cứng.
- Ngày 15 phút: 0:00 mở hết | 4:00 chuông báo vòng 1 | 4:30-7:30 thu | 10:30 báo sân boss | 11:00-14:00 thu | 15:00 đêm. Có hệ số `R.NHANH` để bài test chạy nhanh.
- Vòng 1 khoảng 55% đường kính, vòng 2 trùm sân boss và một dải quanh. Sát thương sương chỉnh lại cho map to: người lạc ngoài sương có khoảng 60-90 giây, càng lâu càng đau, vào lại vòng sáng thì tính lại từ đầu.
- Chạy bứt: ngoài giao tranh giữ nút né thì chạy khoảng 40 stud/giây, tốn thể lực. Thả ra vẫn chạy thường 28.

## Bố cục: cái gì cố định, cái gì xáo
- **Cố định mọi trận:** địa hình (gò, vách, suối, đường), lâu đài ở giữa, vị trí các Ô, hầm mỏ và hầm mộ nằm trong nhóm ô cố định của chúng, tháp canh.
- **Xáo theo seed của TRẬN:** ô nào là địa điểm gì, xoay mặt nào, quái và boss bên trong, rương có gì, điểm bắt đầu, sân boss, tâm vòng sương.
- Cả trận giữ một bố cục. Ngày 2: chỗ đã dọn thì vẫn trống, chỗ chưa dọn thì mạnh lên một bậc, và **boss ngoài map** xuất hiện thêm nhiều.
- Khoảng 40 ô, 3 cỡ: NHỎ (trại, chòi, nhà nguyện, tháp), VỪA (phế tích, nhà thờ lớn, trại chính, hầm mỏ), LỚN (pháo đài, thị trấn). Hai địa điểm cùng loại không nằm sát nhau. Quanh mỗi điểm bắt đầu luôn có trại dễ và một nhà nguyện hoặc Trụ Chuông.

## Địa điểm
| Mã | Là gì | Mỗi trận | Trong đó có gì |
|---|---|---|---|
| `LauDai` | Lâu đài ở giữa map, khoảng 300 x 300 stud, đi lại nhiều tầng | 1 | xem mục riêng |
| `Trai` | Trại nhỏ, quái yếu, rương gỗ | 8-10 | Đốm Sáng, vũ khí thường |
| `TraiChinh` | Trại chính, đông quái, 1 đội trưởng, giá vũ khí, có lái buôn đứng gần | 2 | vũ khí khá |
| `NhaNguyen` | Nhà nguyện | 3 (hiếm khi 4) | +1 bình, thùng vỡ được |
| `NhaThoLon` | Nhà thờ lớn, có boss nhỏ | 2 | rương lớn đôi khi có chìa, thưởng chọn 1 trong 3 |
| `PhaoDai` | Pháo đài: cổng khóa, phải vòng vào hoặc trèo; boss nhỏ trên nóc | 2 | 2 rương quý (dễ có chìa), tấm bản đồ chỉ kho báu và bọ đeo bùa gần đó, lái buôn ngoài cổng |
| `PheTich` | Phế tích có hầm: xuống thang, boss nhỏ gác kho; một phòng giấu sau tường giả (đánh vào thì tan) | 4 | rương kho, thưởng chọn 1 trong 3 |
| `HamMo` | Hầm mỏ | tối đa 3 | một con đặc biệt giữ đá mài, quặng đập ra đá mài |
| `Thap` | Tháp ấn: câu đố ngắn tìm và phá ấn giấu quanh tháp thì cửa mở | 3 | thưởng chọn 1 trong 3 không cần đánh |
| `ThiTran` | Thị trấn nhỏ | 0-1 | lái buôn bán đồ hiếm: đá mài, chìa, bùa |
| `Choi` | Chòi, quan tài lớn, xe hỏng | 4-6 | rương lẻ, đôi khi có chìa |
| `Nguc` | Hầm mộ khóa của bước 7 | 5 | tốn 1 chìa, hạ kẻ canh: chọn 1 trong 2, một món luôn là nhiều Đốm Sáng |
| `LoRen` | Lò rèn của bước 7 | 3, một cái trong lâu đài | |
| `TruChuong` | Trụ Chuông | 10-12, rải đều | lên cấp, hồi máu, bình |
| Boss ngoài map | con lớn đứng giữa đồng | ngày 1: 2-3, ngày 2: 7-8 | Đốm Sáng nhiều, chọn 1 trong 3 |
| `BoDeoBua` | bọ phát sáng chạy trốn | 2-3 | bùa chọn 1 trong 3 |

### Lâu đài: 3 khu, mỗi khu xáo riêng
1. **Sân và tường thành:** 1 trong 3 đội quân (hiệp sĩ sắt / kẻ ném vạc to xác / vệ binh nghi lễ). Rương, giá vũ khí, lò rèn. Vào được từ ít nhất 3 phía.
2. **Hầm:** xuống từ lối cống dưới chân tường, hoặc cầu thang trong nhà nguyện của lâu đài. Một boss vừa, ngẫu nhiên. Hạ xong thì mở cửa phòng kho: mỗi người **chọn 1 trong 3 bùa**.
3. **Nóc:** leo theo hành lang và cầu thang lên. Một boss lớn, ngẫu nhiên. Rất nhiều Đốm Sáng, tỉ lệ bậc cao nhất hơn hẳn chỗ khác.
Mức khuyên dùng: sân cấp 5+, hầm cấp 6+, nóc cấp 8+. Cấp 1 vào thì phải chết nhanh.

## Di chuyển
- **Cột gió** hất lên cao, rơi không mất máu. **Đường chim/dây gió:** bám vào ở cột, đi theo đường định sẵn sang vùng khác. **Bật tường, trèo gờ** thấp hơn khoảng 12 stud. Rơi xuống vực: đưa về mép, mất chút máu.
- Mọi kiểu này phải đi qua `ChongHack` sạch: không kéo oan người mạng trễ, máy gian vẫn bị chặn.

## Bản đồ (phím M)
- Bản đồ nhỏ: vùng quanh mình. Mở to: cả map, kéo, phóng to thu nhỏ, chạm được trên điện thoại.
- Từ đầu trận thấy: Trụ Chuông, lâu đài, địa điểm lớn (biểu tượng theo loại, không ghi trong đó có gì), nhà nguyện, đồng đội, vòng sương. Ngày 2 hiện thêm boss ngoài map. Kho báu, bọ đeo bùa chỉ hiện khi đọc bản đồ trong pháo đài.
- Đã dùng / đã dọn thì biểu tượng mờ đi. Mỗi người **cắm 1 dấu**, cả đội thấy và có mũi tên chỉ hướng.

## Đồ
- Quái thường **có thể rơi vũ khí** hoặc đồ dùng (mỗi người bốc riêng, không ai giành của ai). Đội trưởng, boss nhỏ: chọn 1 trong 3.
- Rương gỗ < rương quý < rương lâu đài. Thùng, bình đất đập vỡ được: Đốm Sáng lẻ, đồ dùng.
- **Đồ dùng, mang tối đa 4 loại**, bấm nhanh được trên điện thoại: thuốc thể lực, bom lửa, dao ném, mỡ bôi vũ khí (thêm sát thương 30 giây), bụi sao (nạp chiêu cuối), bùa trốn sương (chậm mất máu trong sương), bùa tự hồi sinh (chỉ khi chơi một mình).
- Lái buôn ngoài map bán đồ dùng, đá mài; thị trấn bán chìa, đá mài hiếm, bùa.
- Nhịp nhắm tới: hết ngày 1 khoảng cấp 7, hết ngày 2 khoảng cấp 12-13. Đội đi vòng vòng không vào lâu đài vẫn đủ sức đánh đêm.

## Không làm ở bước này
Đổi địa hình cả vùng, thêm loại vũ khí mới, thuộc tính lửa/sét/thánh, nhân vật mới, bán đồ, đăng game. Để bước 10 trở đi.

## Chia việc
**MAP** giữ:
- `tools/tao-map-lon.mjs`, `tests/map-lon.mjs`, `tests/bo-cuc.spec.luau` (mới); `art/BanDoLon.rbxm` (địa hình, lâu đài, cảnh), `art/CongTrinh.rbxm` (mỗi địa điểm 1 Model); `default.project.json`.
- `src/shared/BoCucLogic.luau`, `src/server/BoCuc.luau` (mới): chọn và dựng bố cục. `src/server/DiChuyenMap.luau`, `src/client/DiChuyenMap.luau` (mới): cột gió, đường bay, trèo.
- `RunConfig`, `FogLogic`, `Run`, `Fog`, `Main.server`, `ChongHack`, `DiChuyenLogic`, `CombatConfig` + `CombatLogic` (chỉ phần chạy bứt), `FogView`, `RunView`, `Main.client`, `Controls`, `TouchLayout`, `SuKien` + `SuKienLogic` + `SuKienView` (đường đi trên map mới), `ArtNames`, `Chu/Suong` + `Chu/BanDo` (mới), `Lang`, bài test map, sương, chống hack.

**ĐỒ** giữ:
- `LootLogic`, `Loot`, `LootView`, `BagUi`, `DiaDiem`, `DiaDiemLogic`, `LevelLogic`, `Weapons`, `Mobs`, `MobLogic`, `MobConfig`, `MobPoses`, `MobView`, `DoKhoLogic`, `Hud`, `Fight` (chỉ phần đồ dùng, boss ngoài map), `AutoTestClient`, `AmThanh`, `HuongDanLogic`.
- Mới: `src/shared/{DoDungLogic,BossMapLogic}.luau`, `src/server/{DoDung,CanhGac}.luau`, `src/client/DoDungView.luau`, `Chu/DoDung`, `Chu/DiaDiem9`, `art/QuaiMoi.rbxm`, `art/DoVat9.rbxm` (thùng, quặng, giá vũ khí, bọ, đồ dùng) cùng tool và spec.

Cần sửa file bên kia: nhắn bên kia, hoặc sửa vài dòng rồi báo rõ. Không ai `git add/commit/push`.

## Chỗ nối (cả hai làm đúng tên này ngay từ đầu)
```lua
-- BoCucLogic.plan(seed) -> bảng thuần, cùng seed ra y như nhau
{ xuatPhat = {x,z,yaw}, sanBoss = {{x,z,yaw} x3},
  o = { { id = "O17", loai = "PhaoDai", x, z, yaw, vung = "rung", kieu = 2 }, ... } }
```
- `BoCuc.build(seed)` (server, đầu trận) nhân bản Model từ `ReplicatedStorage.DoHoa.CongTrinh`, đặt vào `workspace.BanDo.CongTrinh`, rồi dựng thư mục mốc `workspace.BanDo.Moc`.
- **Mọi mốc là khối tàng hình, có Attribute `O` (id ô), `DiaDiem` (mã loại) và `Khu` (chỉ lâu đài: `san` / `ham` / `noc`).** Tên mốc: `TamBanDo`, `SanBoss1-6`, `XuatPhat1-8`, `TruChuong<n>`, `NhaNguyen<n>`, `Trai<n>` (Attribute như cũ), `Ruong<n>` (`Bac`, `Kieu` = go / quy / laudai / kho), `Thung<n>`, `Quang<n>`, `GiaVuKhi<n>`, `BossNho<n>`, `BossMap<n>`, `LoRen<n>`, `Nguc<n>`, `LaiBuon<n>` (`Hiem`), `BanDoKho<n>`, `Bo<n>`, `An<n>`, `CuaThap<n>`, `TuongGia<n>`, `CuaKho<n>`, `KhoBua<n>`, `KhoBau<n>`.
- MAP đặt mốc, ĐỒ đọc mốc và sinh đồ, quái. ĐỒ không tự nghĩ toạ độ, MAP không tự đặt quái.
- `BoCuc.state(oId)` / `BoCuc.setState(oId, "xong")`: đã dọn. Bản đồ đọc qua Attribute `Xong` trên mốc; phần riêng từng người (nhà nguyện, rương) lấy từ gói của `Loot`.
- Quái chỉ sinh khi có người trong khoảng 260 stud, dọn khi mọi người xa hơn 400 mà nó không đánh ai. Con đã chết không mọc lại trong ngày. Vẫn giữ trần 60 con, 25 con thức.
- **Nhẹ máy:** bật StreamingEnabled. Mốc và nền đất `ModelStreamingMode = Persistent`; mỗi công trình là một Model `Atomic`. Trước khi dời người đi xa phải `RequestStreamAroundAsync`. Code client không được giả định thấy đủ cả map. Tối đa khoảng 14.000 khối trên server, 3.500 khối quanh một người. 30 khung/giây trên điện thoại tầm trung.

## Xong khi
- 200 seed liền: đủ số địa điểm, không đè nhau, mọi mốc đi bộ tới được, mọi điểm bắt đầu có việc làm trong 20 giây, không chỗ nào kẹt.
- Leo được từ ngoài vào hầm và lên nóc lâu đài bằng nhân vật thật trong Studio.
- Màn điện thoại: bản đồ to, nút đồ dùng, chữ vừa khung, nút từ 44.
- Mọi bài test cũ còn đúng luật thì vẫn qua. Luật đổi theo hợp đồng này thì sửa bài và ghi rõ vì sao.
